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
    // Record Audit Log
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
        },
      },
    });

    return {
      success: true,
      message: 'Notification broadcast recorded successfully',
      data: {
        id: auditLog.id,
        title: dto.title,
        message: dto.message,
        targetRole: dto.targetRole || 'ALL',
        sentAt: auditLog.createdAt,
      },
    };
  }
}
