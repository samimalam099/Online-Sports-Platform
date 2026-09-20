import { Controller, Get, Patch, Param, Query, Body, UseGuards, NotFoundException } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth, ApiQuery } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role, GroundVerificationStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { NotificationsService } from '../notifications/notifications.service';

@ApiTags('Admin Grounds Verification')
@Controller('admin/grounds')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
@ApiBearerAuth()
export class AdminGroundsController {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
  ) {}

  @Get('verification-requests')
  @ApiOperation({ summary: 'List ground verification requests with optional status filter' })
  @ApiQuery({ name: 'status', required: false, enum: GroundVerificationStatus })
  async getVerificationRequests(@Query('status') status?: GroundVerificationStatus) {
    const where: any = {};
    if (status) {
      where.verificationStatus = status;
    }

    const grounds = await this.prisma.ground.findMany({
      where,
      include: {
        owner: {
          select: {
            id: true,
            name: true,
            email: true,
            mobile: true,
          },
        },
      },
      orderBy: { createdAt: 'desc' },
    });

    return {
      data: grounds,
    };
  }

  @Patch(':id/verify')
  @ApiOperation({ summary: 'Approve and verify a ground registration' })
  async verifyGround(
    @Param('id') id: string,
    @CurrentUser('id') adminId: string,
  ) {
    const ground = await this.prisma.ground.findUnique({ where: { id } });
    if (!ground) {
      throw new NotFoundException(`Ground with ID '${id}' not found`);
    }

    const updated = await this.prisma.ground.update({
      where: { id },
      data: {
        verificationStatus: GroundVerificationStatus.VERIFIED,
        isVerified: true,
        verifiedByAdminId: adminId,
        verifiedAt: new Date(),
        rejectionReason: null,
        suspensionReason: null,
      },
    });

    if (ground.ownerId) {
      await this.notificationsService.createNotification({
        userId: ground.ownerId,
        title: 'Ground Registration Approved',
        message: `Your ground "${ground.name}" has been verified and is now live on Playxera!`,
        type: 'GROUND_VERIFICATION',
        metadata: { groundId: id, status: 'VERIFIED' },
      }).catch(() => null);
    }

    return {
      message: 'Ground verified successfully',
      data: updated,
    };
  }

  @Patch(':id/reject')
  @ApiOperation({ summary: 'Reject a ground registration with reason' })
  async rejectGround(
    @Param('id') id: string,
    @Body('reason') reason: string,
  ) {
    const ground = await this.prisma.ground.findUnique({ where: { id } });
    if (!ground) {
      throw new NotFoundException(`Ground with ID '${id}' not found`);
    }

    const updated = await this.prisma.ground.update({
      where: { id },
      data: {
        verificationStatus: GroundVerificationStatus.REJECTED,
        isVerified: false,
        rejectionReason: reason || 'Application did not meet ground verification criteria.',
      },
    });

    if (ground.ownerId) {
      await this.notificationsService.createNotification({
        userId: ground.ownerId,
        title: 'Ground Registration Rejected',
        message: `Your ground "${ground.name}" registration was rejected. Reason: ${reason || 'Details required correction.'}`,
        type: 'GROUND_VERIFICATION',
        metadata: { groundId: id, status: 'REJECTED', reason },
      }).catch(() => null);
    }

    return {
      message: 'Ground registration rejected',
      data: updated,
    };
  }

  @Patch(':id/suspend')
  @ApiOperation({ summary: 'Suspend a live ground with reason' })
  async suspendGround(
    @Param('id') id: string,
    @Body('reason') reason: string,
  ) {
    const ground = await this.prisma.ground.findUnique({ where: { id } });
    if (!ground) {
      throw new NotFoundException(`Ground with ID '${id}' not found`);
    }

    const updated = await this.prisma.ground.update({
      where: { id },
      data: {
        verificationStatus: GroundVerificationStatus.SUSPENDED,
        isVerified: false,
        suspendedAt: new Date(),
        suspensionReason: reason || 'Ground suspended by administrator.',
      },
    });

    if (ground.ownerId) {
      await this.notificationsService.createNotification({
        userId: ground.ownerId,
        title: 'Ground Listing Suspended',
        message: `Your ground "${ground.name}" has been suspended. Reason: ${reason || 'Compliance violation.'}`,
        type: 'GROUND_VERIFICATION',
        metadata: { groundId: id, status: 'SUSPENDED', reason },
      }).catch(() => null);
    }

    return {
      message: 'Ground suspended successfully',
      data: updated,
    };
  }

  @Patch(':id/restore')
  @ApiOperation({ summary: 'Restore a suspended or rejected ground' })
  async restoreGround(@Param('id') id: string) {
    const ground = await this.prisma.ground.findUnique({ where: { id } });
    if (!ground) {
      throw new NotFoundException(`Ground with ID '${id}' not found`);
    }

    const updated = await this.prisma.ground.update({
      where: { id },
      data: {
        verificationStatus: GroundVerificationStatus.VERIFIED,
        isVerified: true,
        rejectionReason: null,
        suspensionReason: null,
        suspendedAt: null,
      },
    });

    if (ground.ownerId) {
      await this.notificationsService.createNotification({
        userId: ground.ownerId,
        title: 'Ground Listing Restored',
        message: `Your ground "${ground.name}" has been restored and is back online!`,
        type: 'GROUND_VERIFICATION',
        metadata: { groundId: id, status: 'VERIFIED' },
      }).catch(() => null);
    }

    return {
      message: 'Ground restored successfully',
      data: updated,
    };
  }
}
