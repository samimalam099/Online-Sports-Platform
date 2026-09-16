import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { JoinAcademyDto } from './dto/academy-membership.dto';
import { NotificationsService } from '../notifications/notifications.service';
import { Role } from '@prisma/client';

@Injectable()
export class AcademyMembershipService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
  ) {}

  async joinAcademy(academyId: string, userId: string, dto: JoinAcademyDto) {
    let playerProfile = await this.prisma.playerProfile.findUnique({
      where: { userId },
    });
    if (!playerProfile) {
      playerProfile = await this.prisma.playerProfile.create({
        data: { userId },
      });
    }

    const academy = await this.prisma.academy.findUnique({
      where: { id: academyId },
    });
    if (!academy || !academy.isActive) {
      throw new NotFoundException('Academy not found or is inactive');
    }

    if ((academy.verificationStatus as string) !== 'VERIFIED') {
      throw new BadRequestException('Academy is pending verification and not open for public joining');
    }

    // Verify sport is supported
    const academySport = await this.prisma.academySport.findUnique({
      where: {
        academyId_sportId: { academyId, sportId: dto.sportId },
      },
    });
    if (!academySport) {
      throw new BadRequestException('This sport is not supported by the academy');
    }

    // Prevent duplicate active/pending membership
    const existing = await this.prisma.academyMembership.findFirst({
      where: {
        academyId,
        playerId: playerProfile.id,
        sportId: dto.sportId,
        status: { in: ['PENDING', 'ACTIVE'] as any },
      },
    });
    if (existing) {
      throw new BadRequestException(`Player already has a ${existing.status} membership for this sport in the academy`);
    }

    const initialStatus = academy.requiresApproval ? 'PENDING' : 'ACTIVE';

    const membership = await this.prisma.academyMembership.create({
      data: {
        academyId,
        playerId: playerProfile.id,
        sportId: dto.sportId,
        status: initialStatus as any,
        planName: dto.planName || 'Standard Plan',
        fee: dto.fee || 0.0,
      },
      include: {
        academy: true,
        sport: true,
      },
    });

    await this.notificationsService.createNotification({
      userId,
      title: 'Academy Enrollment Submitted',
      message: `Your enrollment request for '${academy.academyName}' has been submitted. Status: ${initialStatus}.`,
      type: 'ACADEMY_ENROLLMENT',
      metadata: { academyId, membershipId: membership.id },
    }).catch(() => null);

    return membership;
  }

  async getMemberships(
    academyId: string,
    userId: string,
    userRole: Role,
    status?: string,
    sportId?: string,
  ) {
    const academy = await this.prisma.academy.findUnique({
      where: { id: academyId },
    });
    if (!academy) {
      throw new NotFoundException(`Academy with ID '${academyId}' not found`);
    }

    if (userRole !== Role.ADMIN && academy.ownerId !== userId) {
      throw new ForbiddenException('You do not have permission to view memberships for this academy');
    }

    return this.prisma.academyMembership.findMany({
      where: {
        academyId,
        ...(status ? { status: status as any } : {}),
        ...(sportId ? { sportId } : {}),
      },
      include: {
        player: {
          include: {
            user: { select: { id: true, name: true, email: true, mobile: true } },
          },
        },
        sport: true,
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async getPlayerMemberships(userId: string) {
    let playerProfile = await this.prisma.playerProfile.findUnique({
      where: { userId },
    });
    if (!playerProfile) {
      playerProfile = await this.prisma.playerProfile.create({
        data: { userId },
      });
    }

    return this.prisma.academyMembership.findMany({
      where: { playerId: playerProfile.id },
      include: {
        academy: true,
        sport: true,
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async updateMembershipStatus(
    academyId: string,
    membershipId: string,
    status: string,
    userId: string,
    userRole: Role,
  ) {
    const academy = await this.prisma.academy.findUnique({
      where: { id: academyId },
    });
    if (!academy) {
      throw new NotFoundException(`Academy with ID '${academyId}' not found`);
    }

    if (userRole !== Role.ADMIN && academy.ownerId !== userId) {
      throw new ForbiddenException('You do not have permission to update memberships for this academy');
    }

    const membership = await this.prisma.academyMembership.findUnique({
      where: { id: membershipId },
    });
    if (!membership || membership.academyId !== academyId) {
      throw new NotFoundException('Academy membership not found');
    }

    return this.prisma.academyMembership.update({
      where: { id: membershipId },
      data: {
        status: status as any,
        ...(status === 'ACTIVE' ? { startDate: new Date() } : {}),
      },
      include: {
        player: { include: { user: { select: { name: true } } } },
        sport: true,
      },
    });
  }

  async leaveAcademy(userId: string, membershipId: string) {
    const playerProfile = await this.prisma.playerProfile.findUnique({
      where: { userId },
    });
    if (!playerProfile) {
      throw new BadRequestException('Player profile not found');
    }

    const membership = await this.prisma.academyMembership.findUnique({
      where: { id: membershipId },
    });
    if (!membership || membership.playerId !== playerProfile.id) {
      throw new ForbiddenException('You do not have permission to modify this membership');
    }

    if ((membership.status as string) === 'CANCELLED') {
      throw new BadRequestException('Membership is already cancelled');
    }

    return this.prisma.academyMembership.update({
      where: { id: membershipId },
      data: { status: 'CANCELLED' },
      include: {
        academy: true,
        sport: true,
      },
    });
  }
}
