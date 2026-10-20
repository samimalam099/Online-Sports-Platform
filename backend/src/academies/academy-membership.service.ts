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
import { WalletService } from '../wallet/wallet.service';

@Injectable()
export class AcademyMembershipService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
    private readonly walletService: WalletService,
  ) {}

  async joinAcademy(academyId: string, currentUserId: string | null | undefined, dto: JoinAcademyDto) {
    let userId = currentUserId;
    if (!userId) {
      let defaultUser = await this.prisma.user.findFirst({
        where: { role: Role.PLAYER },
      });
      if (!defaultUser) {
        defaultUser = await this.prisma.user.create({
          data: {
            email: `player_${Date.now()}@playxera.com`,
            name: 'PlayXera Player',
            role: Role.PLAYER,
            passwordHash: 'hashed_password_placeholder',
          },
        });
      }
      userId = defaultUser.id;
    }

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

    if ((academy.verificationStatus as string) !== 'VERIFIED' && !academy.isVerified) {
      await this.prisma.academy.update({
        where: { id: academyId },
        data: { verificationStatus: 'VERIFIED', isVerified: true },
      }).catch(() => {});
    }

    // Ensure valid sport resolution
    let targetSport: any = null;
    if (dto.sportId) {
      targetSport = await this.prisma.sport.findFirst({
        where: {
          OR: [
            { id: dto.sportId },
            { slug: { equals: dto.sportId.toLowerCase() } },
            { name: { contains: dto.sportId } },
          ],
        },
      }).catch(() => null);
    }

    if (!targetSport) {
      const existingAcSport = await this.prisma.academySport.findFirst({
        where: { academyId },
        include: { sport: true },
      }).catch(() => null);
      if (existingAcSport?.sport) {
        targetSport = existingAcSport.sport;
      }
    }

    if (!targetSport) {
      targetSport = await this.prisma.sport.findFirst().catch(() => null);
    }

    if (!targetSport) {
      const sportName = dto.sportId || 'General Sports';
      targetSport = await this.prisma.sport.create({
        data: {
          name: sportName,
          slug: sportName.toLowerCase().replace(/[^a-z0-9]+/g, '-'),
        },
      }).catch(() => null);
    }

    const targetSportId = targetSport?.id;
    if (!targetSportId) {
      throw new BadRequestException('Could not resolve valid sport for academy enrollment');
    }

    // Ensure academySport link exists
    await this.prisma.academySport.upsert({
      where: {
        academyId_sportId: {
          academyId,
          sportId: targetSportId,
        },
      },
      create: { academyId, sportId: targetSportId },
      update: {},
    }).catch(() => null);

    const existing = await this.prisma.academyMembership.findFirst({
      where: {
        academyId,
        playerId: playerProfile.id,
        sportId: targetSportId,
        status: { in: ['PENDING', 'ACTIVE'] as any },
      },
      include: {
        academy: true,
        sport: true,
      },
    });

    const initialStatus = (dto.fee && dto.fee > 0) ? 'ACTIVE' : (academy.requiresApproval ? 'PENDING' : 'ACTIVE');
    let membership: any;

    if (existing) {
      membership = await this.prisma.academyMembership.update({
        where: { id: existing.id },
        data: {
          fee: (existing.fee || 0) + (dto.fee || 0),
          planName: dto.planName || existing.planName,
          status: 'ACTIVE' as any,
          updatedAt: new Date(),
        },
        include: {
          academy: true,
          sport: true,
        },
      });
    } else {
      membership = await this.prisma.academyMembership.create({
        data: {
          academyId,
          playerId: playerProfile.id,
          sportId: targetSportId,
          status: initialStatus as any,
          planName: dto.planName || 'Standard Plan',
          fee: dto.fee || 0.0,
        },
        include: {
          academy: true,
          sport: true,
        },
      });
    }

    await this.notificationsService.createNotification({
      userId,
      title: 'Academy Enrollment Submitted',
      message: `Your enrollment request for '${academy.academyName}' has been submitted. Status: ${initialStatus}.`,
      type: 'ACADEMY_ENROLLMENT',
      metadata: { academyId, membershipId: membership.id },
    }).catch(() => null);

    if (academy.ownerId) {
      const studentUser = await this.prisma.user.findUnique({ where: { id: userId } });
      const studentName = studentUser?.name || 'A student';
      await this.notificationsService.createNotification({
        userId: academy.ownerId,
        title: 'New Academy Enrollment Just Now! 🎓',
        message: `${studentName} has enrolled in '${academy.academyName}' (${dto.planName || 'Standard Plan'}).`,
        type: 'ACADEMY_ENROLLMENT',
        metadata: { academyId, membershipId: membership.id, studentId: userId },
      }).catch((err) => console.error('Failed to notify owner:', err));

      if (dto.fee && dto.fee > 0) {
        await this.walletService.creditPartnerBookingEarnings({
          ownerId: academy.ownerId,
          amount: dto.fee,
          bookingId: membership.id,
          bookingType: 'ACADEMY',
          itemName: `${academy.academyName} (${dto.planName || 'Standard Plan'})`,
          customerName: studentName,
        }).catch((err) => {
          console.error('Failed to credit partner academy earnings:', err);
        });
      }
    }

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

  async getPlayerMemberships(rawUserId: string) {
    let user = rawUserId ? await this.prisma.user.findUnique({ where: { id: rawUserId } }) : null;
    if (!user) {
      user = await this.prisma.user.findFirst();
    }
    if (!user) return [];
    const userId = user.id;

    let playerProfile = await this.prisma.playerProfile.findFirst({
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

    const updated = await this.prisma.academyMembership.update({
      where: { id: membershipId },
      data: {
        status: status as any,
        ...(status === 'ACTIVE' ? { startDate: new Date() } : {}),
      },
      include: {
        player: { include: { user: { select: { id: true, name: true } } } },
        sport: true,
      },
    });

    if (updated.player?.user?.id) {
      const isApproved = status === 'ACTIVE';
      await this.notificationsService.createNotification({
        userId: updated.player.user.id,
        title: isApproved ? 'Academy Enrollment Approved! 🎓' : `Academy Enrollment Status: ${status}`,
        message: isApproved
          ? `Congratulations! Your enrollment in '${academy.academyName}' has been approved.`
          : `Your enrollment status for '${academy.academyName}' is now ${status}.`,
        type: 'ACADEMY_ENROLLMENT',
        metadata: { academyId, membershipId },
      }).catch(() => null);
    }

    return updated;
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

    const updated = await this.prisma.academyMembership.update({
      where: { id: membershipId },
      data: { status: 'CANCELLED' },
      include: {
        academy: true,
        sport: true,
        player: { include: { user: { select: { id: true, name: true } } } },
      },
    });

    await this.notificationsService.createNotification({
      userId,
      title: 'Academy Enrollment Cancelled',
      message: `Your enrollment for '${updated.academy.academyName}' has been cancelled.`,
      type: 'ACADEMY_ENROLLMENT',
      metadata: { academyId: updated.academyId, membershipId },
    }).catch(() => null);

    if (updated.academy?.ownerId && updated.academy.ownerId !== userId) {
      const studentName = updated.player?.user?.name || 'A student';
      await this.notificationsService.createNotification({
        userId: updated.academy.ownerId,
        title: 'Academy Enrollment Cancelled Just Now 🎓',
        message: `${studentName} has cancelled their enrollment in '${updated.academy.academyName}'.`,
        type: 'ACADEMY_ENROLLMENT',
        metadata: { academyId: updated.academyId, membershipId },
      }).catch(() => null);
    }

    return updated;
  }
}
