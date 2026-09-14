import { Controller, Post, Body, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Controller('admin/notifications')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
export class AdminNotificationsController {
  constructor(private readonly prisma: PrismaService) {}

  @Post('broadcast')
  async broadcastNotification(
    @Body() dto: { title: string; message: string; targetRole?: Role; sportId?: string },
    @CurrentUser('id') adminId: string,
  ) {
    // 1. Fetch matching target users
    const whereCondition = dto.targetRole
      ? { role: dto.targetRole, isActive: true }
      : { isActive: true };

    const users = await this.prisma.user.findMany({
      where: whereCondition,
      select: { id: true },
    });

    // 2. Create in-app Notifications for target users
    if (users.length > 0) {
      await this.prisma.notification.createMany({
        data: users.map((u) => ({
          userId: u.id,
          title: dto.title,
          message: dto.message,
          type: 'ADMIN_ANNOUNCEMENT',
          metadata: dto.sportId ? ({ sportId: dto.sportId } as any) : undefined,
        })),
      });
    }

    // 3. Record Audit Log
    const auditLog = await this.prisma.auditLog.create({
      data: {
        adminId,
        action: 'BROADCAST_NOTIFICATION',
        resourceType: 'NOTIFICATION',
        metadata: {
          title: dto.title,
          message: dto.message,
          targetRole: dto.targetRole || 'ALL',
          sportId: dto.sportId || null,
          recipientCount: users.length,
        },
      },
    });

    return {
      success: true,
      message: `Notification broadcast sent successfully to ${users.length} users`,
      data: {
        id: auditLog.id,
        title: dto.title,
        message: dto.message,
        targetRole: dto.targetRole || 'ALL',
        recipientCount: users.length,
        sentAt: auditLog.createdAt,
      },
    };
  }
}
