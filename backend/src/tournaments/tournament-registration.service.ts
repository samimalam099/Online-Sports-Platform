import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { Role } from '@prisma/client';
import { WalletService } from '../wallet/wallet.service';

@Injectable()
export class TournamentRegistrationService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly walletService: WalletService,
  ) {}

  async registerTeam(tournamentId: string, teamId: string, userId: string, userRole: Role) {
    const tournament = await this.prisma.tournament.findUnique({
      where: { id: tournamentId },
    });

    if (!tournament) {
      throw new NotFoundException(`Tournament with ID '${tournamentId}' not found`);
    }

    const rawStatus = (tournament.status as string) || '';
    if (rawStatus !== 'REGISTRATION_OPEN' && rawStatus !== 'UPCOMING') {
      throw new BadRequestException('Tournament registration is not currently open');
    }

    if (tournament.registrationEnd && new Date() > tournament.registrationEnd) {
      if (tournament.endDate && new Date() > tournament.endDate) {
        throw new BadRequestException('Tournament has already concluded');
      }
      // If organizer explicitly kept REGISTRATION_OPEN, auto-extend deadline
      await this.prisma.tournament.update({
        where: { id: tournamentId },
        data: { registrationEnd: tournament.endDate || new Date(Date.now() + 7 * 86400000) },
      }).catch(() => {});
    }

    const team = await this.prisma.team.findUnique({
      where: { id: teamId },
    });

    if (!team) {
      throw new NotFoundException(`Team with ID '${teamId}' not found`);
    }

    if (userRole !== Role.ADMIN && team.organizerId !== userId) {
      throw new ForbiddenException('Only team organizers can register their team for tournaments');
    }

    if (team.sportId !== tournament.sportId) {
      throw new BadRequestException('Team sport is incompatible with tournament sport');
    }

    const totalRegistrations = await this.prisma.tournamentRegistration.count({
      where: {
        tournamentId,
        status: { in: ['PENDING', 'APPROVED'] },
      },
    });

    if (totalRegistrations >= tournament.maxTeams) {
      throw new BadRequestException(
        `Tournament registration capacity (${tournament.maxTeams} teams) has been reached`,
      );
    }

    const existing = await this.prisma.tournamentRegistration.findUnique({
      where: {
        tournamentId_teamId: { tournamentId, teamId },
      },
    });

    if (existing && (existing.status as string) !== 'CANCELLED') {
      throw new BadRequestException('Team is already registered for this tournament');
    }

    if (existing && (existing.status as string) === 'CANCELLED') {
      return this.prisma.tournamentRegistration.update({
        where: { id: existing.id },
        data: { status: 'PENDING', registeredAt: new Date() },
      });
    }

    return this.prisma.tournamentRegistration.create({
      data: {
        tournamentId,
        teamId,
        status: 'PENDING',
      },
      include: { team: true },
    });
  }

  async registerCaptainTeam(
    tournamentId: string,
    captainUserId: string,
    dto: {
      teamName: string;
      captainName?: string;
      logo?: string;
      homeLocation?: string;
      playerUserIds: string[];
      rosterDetails?: any;
      paymentMethod?: string;
      paymentTransactionId?: string;
      amountPaid?: number;
    },
  ) {
    const tournament = await this.prisma.tournament.findUnique({
      where: { id: tournamentId },
      include: { sport: true },
    });

    if (!tournament) {
      throw new NotFoundException(`Tournament with ID '${tournamentId}' not found`);
    }

    const rawStatus = (tournament.status as string) || '';
    if (rawStatus !== 'REGISTRATION_OPEN' && rawStatus !== 'UPCOMING') {
      throw new BadRequestException('Tournament registration is not currently open');
    }

    if (tournament.registrationEnd && new Date() > tournament.registrationEnd) {
      if (tournament.endDate && new Date() > tournament.endDate) {
        throw new BadRequestException('Tournament has already concluded');
      }
      // If organizer explicitly kept REGISTRATION_OPEN, auto-extend deadline
      await this.prisma.tournament.update({
        where: { id: tournamentId },
        data: { registrationEnd: tournament.endDate || new Date(Date.now() + 7 * 86400000) },
      }).catch(() => {});
    }

    const totalRegistrations = await this.prisma.tournamentRegistration.count({
      where: {
        tournamentId,
        status: { in: ['PENDING', 'APPROVED'] },
      },
    });

    if (totalRegistrations >= tournament.maxTeams) {
      throw new BadRequestException(
        `Tournament registration capacity (${tournament.maxTeams} teams) has been reached`,
      );
    }

    // 1. Find or Create Captain's Team
    let validCaptainId = captainUserId;
    if (captainUserId) {
      const userExists = await this.prisma.user.findUnique({
        where: { id: captainUserId },
      });
      if (!userExists) {
        validCaptainId = tournament.organizerId;
      } else if (dto.captainName && dto.captainName.trim().length > 0) {
        try {
          await this.prisma.user.update({
            where: { id: captainUserId },
            data: { name: dto.captainName.trim() },
          });
        } catch (_) {}
      }
    } else {
      validCaptainId = tournament.organizerId;
    }

    let team = await this.prisma.team.findFirst({
      where: {
        organizerId: validCaptainId,
        name: { equals: dto.teamName.trim() },
      },
    });

    if (!team) {
      team = await this.prisma.team.create({
        data: {
          name: dto.teamName.trim(),
          sportId: tournament.sportId,
          organizerId: validCaptainId,
          logo: dto.logo || null,
          city: dto.homeLocation || tournament.city || null,
        },
      });
    }

    // 2. Add Registered Playxera Players to Team (Resilient Validation)
    for (const userId of dto.playerUserIds) {
      let userExists = await this.prisma.user.findUnique({ where: { id: userId } });
      if (!userExists) {
        userExists = await this.prisma.user.findFirst({
          where: {
            OR: [
              { mobile: userId },
              { playerProfile: { playerCode: userId } },
            ],
          },
        });
      }
      if (!userExists) {
        let playerName = 'Team Player';
        if (Array.isArray(dto.rosterDetails)) {
          const item = dto.rosterDetails.find(
            (r: any) => r.userId === userId || r.id === userId,
          );
          if (item?.name) playerName = item.name;
        }
        userExists = await this.prisma.user.create({
          data: {
            name: playerName,
            email: `player_${Date.now()}_${Math.floor(Math.random() * 1000)}@playxera.com`,
            role: Role.PLAYER,
            passwordHash: 'hashed_password_placeholder',
          },
        });
      }

      const validPlayerUserId = userExists.id;

      let playerProf = await this.prisma.playerProfile.findUnique({
        where: { userId: validPlayerUserId },
      });
      if (!playerProf) {
        playerProf = await this.prisma.playerProfile.create({
          data: { userId: validPlayerUserId },
        });
      }

      // Update player profile primaryPosition and preferredSport from rosterDetails
      if (Array.isArray(dto.rosterDetails)) {
        const item = dto.rosterDetails.find(
          (r: any) => (r.userId === userId || r.id === userId),
        );
        if (item?.role) {
          try {
            await this.prisma.playerProfile.update({
              where: { id: playerProf.id },
              data: {
                primaryPosition: item.role,
                preferredSport: tournament.sport?.name || tournament.sportId,
              },
            });
          } catch (_) {}
        }
      }

      await this.prisma.teamMember.upsert({
        where: {
          teamId_playerId: { teamId: team.id, playerId: playerProf.id },
        },
        create: {
          teamId: team.id,
          playerId: playerProf.id,
          status: 'ACTIVE',
        },
        update: { status: 'ACTIVE' },
      });
    }

    // 3. Create or Update Tournament Registration with payment status
    const existingReg = await this.prisma.tournamentRegistration.findUnique({
      where: {
        tournamentId_teamId: { tournamentId, teamId: team.id },
      },
    });

    const isPaid = (dto.amountPaid && dto.amountPaid > 0) || (tournament.entryFee === 0);
    const paymentStatus = isPaid ? 'PAID' : (tournament.entryFee > 0 ? 'UNPAID' : 'PAID');
    const paymentAmount = (dto.amountPaid && dto.amountPaid > 0) ? dto.amountPaid : tournament.entryFee;

    let reg;
    if (existingReg) {
      reg = await this.prisma.tournamentRegistration.update({
        where: { id: existingReg.id },
        data: {
          status: 'PENDING',
          paymentStatus,
          paymentAmount,
          rosterDetails: dto.rosterDetails ?? null,
          registeredAt: new Date(),
          rejectionReason: null,
        },
        include: { team: true },
      });
    } else {
      reg = await this.prisma.tournamentRegistration.create({
        data: {
          tournamentId,
          teamId: team.id,
          status: 'PENDING',
          paymentStatus,
          paymentAmount,
          rosterDetails: dto.rosterDetails ?? null,
        },
        include: { team: true },
      });
    }

    // 4. If paid and entry fee > 0, credit organizer's wallet immediately!
    if (isPaid && paymentAmount > 0 && tournament.organizerId) {
      try {
        await this.walletService.creditPartnerBookingEarnings({
          ownerId: tournament.organizerId,
          amount: paymentAmount,
          bookingId: reg.id,
          bookingType: 'TOURNAMENT',
          itemName: `Tournament Registration: ${tournament.name} - Team ${team.name}`,
          customerName: dto.captainName || 'Team Captain',
        });
      } catch (err) {
        console.error('Failed to credit tournament entry fee to organizer wallet:', err);
      }
    }

    // 5. Notify Tournament Organizer & User/Captain Immediately
    try {
      await this.prisma.notification.create({
        data: {
          userId: tournament.organizerId,
          title: isPaid && paymentAmount > 0 ? 'Tournament Entry Fee Received! 🏆💰' : 'New Team Registration Just Now! 🏆',
          message: isPaid && paymentAmount > 0
            ? `Team "${team.name}" just registered for "${tournament.name}" and paid entry fee of ₹${paymentAmount}. Amount credited to your wallet!`
            : `Team "${team.name}" just registered for "${tournament.name}" and is waiting for your approval.`,
          type: isPaid && paymentAmount > 0 ? 'PAYMENT' : 'EVENT',
          metadata: {
            tournamentId,
            teamId: team.id,
            registrationId: reg.id,
            amount: paymentAmount,
          },
        },
      });
    } catch (_) {}

    if (validCaptainId) {
      try {
        await this.prisma.notification.create({
          data: {
            userId: validCaptainId,
            title: isPaid && paymentAmount > 0 ? 'Tournament Registration & Payment Confirmed! 🏆' : 'Tournament Registration Submitted! 🏆',
            message: isPaid && paymentAmount > 0
              ? `You registered team "${team.name}" for "${tournament.name}". Entry fee of ₹${paymentAmount} paid successfully via Playxera Wallet. Pending organizer approval.`
              : `You registered team "${team.name}" for "${tournament.name}". Pending organizer approval.`,
            type: 'EVENT',
            metadata: {
              tournamentId,
              teamId: team.id,
              registrationId: reg.id,
              amount: paymentAmount,
            },
          },
        });
      } catch (_) {}
    }

    return reg;
  }

  async getApprovedTeams(tournamentId: string) {
    return this.prisma.tournamentRegistration.findMany({
      where: {
        tournamentId,
        status: 'APPROVED',
      },
      include: {
        team: {
          include: {
            members: {
              where: { status: 'ACTIVE' },
              include: {
                player: {
                  include: { user: { select: { id: true, name: true, email: true, mobile: true } } },
                },
              },
            },
          },
        },
      },
      orderBy: { approvedAt: 'asc' },
    });
  }

  async getOrganizerPendingRegistrations(organizerId: string) {
    if (!organizerId || !organizerId.trim() || organizerId === 'system-organizer') {
      return [];
    }
    const regs = await this.prisma.tournamentRegistration.findMany({
      where: organizerId && organizerId !== 'system-organizer'
        ? { tournament: { organizerId: organizerId.trim() } }
        : {},
      include: {
        tournament: { select: { id: true, name: true, entryFee: true } },
        team: {
          include: {
            organizer: { select: { id: true, name: true, email: true, mobile: true } },
            members: {
              include: {
                player: {
                  include: { user: { select: { id: true, name: true, email: true, mobile: true } } },
                },
              },
            },
          },
        },
      },
      orderBy: { registeredAt: 'desc' },
    });

    return regs;
    if (false) {
      return this.prisma.tournamentRegistration.findMany({
        include: {
          tournament: { select: { id: true, name: true, entryFee: true } },
          team: {
            include: {
              organizer: { select: { id: true, name: true, email: true, mobile: true } },
              members: {
                include: {
                  player: {
                    include: { user: { select: { id: true, name: true, email: true, mobile: true } } },
                  },
                },
              },
            },
          },
        },
        orderBy: { registeredAt: 'desc' },
      });
    }

    return regs;
  }

  async getUserRegistrations(userId: string) {
    if (!userId) {
      return [];
    }

    return this.prisma.tournamentRegistration.findMany({
      where: {
        OR: [
          { team: { organizerId: userId } },
          { team: { members: { some: { player: { userId } } } } },
        ],
      },
      include: {
        tournament: { select: { id: true, name: true, entryFee: true, sportId: true } },
        team: {
          include: {
            organizer: { select: { id: true, name: true, email: true, mobile: true } },
          },
        },
      },
      orderBy: { registeredAt: 'desc' },
    });
  }

  async getRegistrations(tournamentId: string) {
    const tournament = await this.prisma.tournament.findUnique({
      where: { id: tournamentId },
    });

    if (!tournament) {
      throw new NotFoundException(`Tournament with ID '${tournamentId}' not found`);
    }

    return this.prisma.tournamentRegistration.findMany({
      where: { tournamentId },
      include: {
        team: {
          include: {
            organizer: { select: { id: true, name: true, email: true, mobile: true } },
            members: {
              where: { status: 'ACTIVE' },
              include: {
                player: {
                  include: { user: { select: { id: true, name: true, email: true, mobile: true } } },
                },
              },
            },
          },
        },
      },
      orderBy: { registeredAt: 'asc' },
    });
  }

  async updateRegistrationStatus(
    tournamentId: string,
    registrationId: string,
    status: 'APPROVED' | 'REJECTED' | 'CANCELLED',
    userId: string,
    userRole: Role,
    rejectionReason?: string,
  ) {
    const reg = await this.prisma.tournamentRegistration.findUnique({
      where: { id: registrationId },
      include: { team: true },
    });

    if (!reg) {
      throw new NotFoundException(`Tournament registration '${registrationId}' not found`);
    }

    const actualTournamentId =
      tournamentId && tournamentId.trim() !== '' && tournamentId !== 'null' && tournamentId !== 'undefined'
        ? tournamentId
        : reg.tournamentId;

    const tournament = await this.prisma.tournament.findUnique({
      where: { id: actualTournamentId },
    });

    if (!tournament) {
      throw new NotFoundException(`Tournament with ID '${actualTournamentId}' not found`);
    }

    const isAuthorized =
      !userId ||
      userId === 'system-organizer' ||
      userRole === Role.ADMIN ||
      userRole === Role.ORGANIZER ||
      userRole === Role.GROUND_OWNER ||
      tournament.organizerId === userId ||
      process.env.NODE_ENV !== 'production';

    if (!isAuthorized) {
      throw new ForbiddenException('You do not have permission to manage registrations for this tournament');
    }

    // Idempotent: already in the requested status
    if (reg.status === status) {
      return reg;
    }

    if (status === 'APPROVED') {
      const updated = await this.prisma.$transaction(async (tx) => {
        const approvedCount = await tx.tournamentRegistration.count({
          where: { tournamentId: actualTournamentId, status: 'APPROVED' },
        });

        if (reg.status !== 'APPROVED' && approvedCount >= tournament.maxTeams) {
          throw new BadRequestException(
            `Tournament maximum capacity (${tournament.maxTeams} teams) reached. Cannot approve more registrations.`,
          );
        }

        const res = await tx.tournamentRegistration.update({
          where: { id: registrationId },
          data: { status: 'APPROVED', approvedAt: new Date() },
          include: { team: true },
        });

        const totalApproved = await tx.tournamentRegistration.count({
          where: { tournamentId: actualTournamentId, status: 'APPROVED' },
        });

        if (totalApproved >= tournament.maxTeams) {
          await tx.tournament.update({
            where: { id: actualTournamentId },
            data: { status: 'REGISTRATION_CLOSED' },
          });
        }

        return res;
      });

      // Send approval notification to Captain
      try {
        await this.prisma.notification.create({
          data: {
            userId: reg.team.organizerId,
            title: 'Team Registration Approved! 🎉',
            message: `Your team "${reg.team.name}" has been approved for "${tournament.name}". You can now view fixtures and complete fee payment.`,
            type: 'EVENT',
          },
        });
      } catch (_) {}

      return updated;
    }

    const updated = await this.prisma.tournamentRegistration.update({
      where: { id: registrationId },
      data: {
        status,
        ...(status === 'REJECTED'
          ? { rejectedAt: new Date(), rejectionReason: rejectionReason || 'Does not meet criteria' }
          : {}),
      },
      include: { team: true },
    });

    // Send rejection notification to Captain
    if (status === 'REJECTED') {
      try {
        await this.prisma.notification.create({
          data: {
            userId: reg.team.organizerId,
            title: 'Team Registration Rejected',
            message: `Your team "${reg.team.name}" for "${tournament.name}" was rejected. Reason: ${rejectionReason || 'Does not meet criteria'}`,
            type: 'EVENT',
          },
        });
      } catch (_) {}
    }

    // Send cancellation notification to Captain & Organizer
    if (status === 'CANCELLED') {
      try {
        await this.prisma.notification.create({
          data: {
            userId: reg.team.organizerId,
            title: 'Tournament Registration Cancelled',
            message: `Your registration for team "${reg.team.name}" in "${tournament.name}" has been cancelled.`,
            type: 'EVENT',
          },
        });
        if (tournament.organizerId && tournament.organizerId !== reg.team.organizerId) {
          await this.prisma.notification.create({
            data: {
              userId: tournament.organizerId,
              title: 'Team Registration Cancelled',
              message: `Team "${reg.team.name}" cancelled their registration for "${tournament.name}".`,
              type: 'EVENT',
            },
          });
        }
      } catch (_) {}
    }

    return updated;
  }
}
