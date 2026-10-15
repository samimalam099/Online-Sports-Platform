import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateMatchDto } from './dto/create-match.dto';
import { UpdateMatchDto } from './dto/update-match.dto';
import { SelectPlayerDto } from './dto/select-player.dto';
import { AssignCaptainDto } from './dto/assign-captain.dto';
import { UpdateMatchScoreDto } from './dto/update-match-score.dto';
import { NotificationsService } from '../notifications/notifications.service';
import { Role, Prisma } from '@prisma/client';

@Injectable()
export class MatchesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
  ) {}

  async create(organizerId: string, dto: CreateMatchDto) {
    const sport = await this.prisma.sport.findUnique({
      where: { id: dto.sportId },
    });
    if (!sport) {
      throw new BadRequestException(`Sport with ID '${dto.sportId}' not found`);
    }

    const scheduledAt = new Date(dto.scheduledAt);
    const regStart = dto.registrationStart ? new Date(dto.registrationStart) : null;
    const regEnd = dto.registrationEnd ? new Date(dto.registrationEnd) : null;

    if (regStart && regEnd && regEnd < regStart) {
      throw new BadRequestException('Registration end date must be after registration start date');
    }

    const createdMatch = await this.prisma.match.create({
      data: {
        sportId: dto.sportId,
        organizerId,
        title: dto.title,
        description: dto.description || null,
        matchType: dto.matchType || 'FRIENDLY',
        venue: dto.venue || null,
        city: dto.city || null,
        state: dto.state || null,
        country: dto.country || null,
        scheduledAt,
        registrationStart: regStart,
        registrationEnd: regEnd,
        maxPlayers: dto.maxPlayers || 22,
        status: (dto.status as any) || 'REGISTRATION_OPEN',
      },
      include: {
        sport: true,
        organizer: { select: { id: true, name: true, role: true } },
      },
    });

    await this.notificationsService.createNotification({
      userId: organizerId,
      title: 'Match Created Successfully',
      message: `Your match '${dto.title}' has been created.`,
      type: 'MATCH_UPDATE',
      metadata: { matchId: createdMatch.id },
    }).catch(() => null);

    return createdMatch;
  }

  async findAll(
    sportId?: string,
    city?: string,
    status?: string,
    matchType?: string,
    search?: string,
    page = 1,
    limit = 20,
  ) {
    if (sportId && typeof sportId === 'object') {
      const filterObj = sportId as any;
      sportId = filterObj.sportId;
      city = filterObj.city;
      status = filterObj.status;
      matchType = filterObj.matchType;
      search = filterObj.search;
      if (filterObj.page) page = parseInt(filterObj.page, 10) || 1;
      if (filterObj.limit) limit = parseInt(filterObj.limit, 10) || 20;
    }

    const pageNum = typeof page === 'number' ? page : parseInt(page as any, 10) || 1;
    const limitNum = typeof limit === 'number' ? limit : parseInt(limit as any, 10) || 20;
    const skip = (pageNum - 1) * limitNum;

    const where: Prisma.MatchWhereInput = {};
    if (typeof sportId === 'string' && sportId.trim()) where.sportId = sportId;
    if (typeof city === 'string' && city.trim()) where.city = { contains: city };
    if (typeof status === 'string' && status.trim()) where.status = status as any;
    if (typeof matchType === 'string' && matchType.trim()) where.matchType = matchType;
    if (typeof search === 'string' && search.trim()) {
      where.OR = [
        { title: { contains: search } },
        { description: { contains: search } },
        { venue: { contains: search } },
      ];
    }

    const [data, total] = await Promise.all([
      this.prisma.match.findMany({
        where,
        skip,
        take: limitNum,
        include: {
          sport: true,
          organizer: { select: { id: true, name: true, role: true } },
          matchTeams: { include: { team: true } },
        },
        orderBy: { scheduledAt: 'asc' },
      }),
      this.prisma.match.count({ where }),
    ]);

    const totalPages = Math.ceil(total / limitNum) || 1;

    const now = new Date();
    const formattedData = data.map((m) => {
      if (
        m.scheduledAt &&
        new Date(m.scheduledAt) < now &&
        (m.status === 'REGISTRATION_OPEN' ||
          m.status === 'UPCOMING' ||
          (m.status as string) === 'SCHEDULED')
      ) {
        return { ...m, status: 'COMPLETED' as any };
      }
      return m;
    });

    return {
      data: formattedData,
      meta: { page: pageNum, limit: limitNum, total, totalPages },
    };
  }

  async findOne(id: string) {
    const match = await this.prisma.match.findUnique({
      where: { id },
      include: {
        sport: true,
        organizer: { select: { id: true, name: true, role: true } },
        registrations: {
          include: {
            player: {
              include: { user: { select: { id: true, name: true, email: true } } },
            },
          },
        },
        matchTeams: { include: { team: true } },
        matchPlayers: {
          include: {
            player: {
              include: { user: { select: { id: true, name: true } } },
            },
            team: true,
          },
        },
      },
    });

    if (!match) {
      throw new NotFoundException(`Match with ID '${id}' not found`);
    }

    return match;
  }

  async update(id: string, userId: string, role: Role, dto: UpdateMatchDto) {
    const match = await this.findOne(id);

    if (role !== Role.ADMIN && match.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to manage this match');
    }

    const { sportId, status, ...restDto } = dto;

    return this.prisma.match.update({
      where: { id },
      data: {
        ...restDto,
        ...(status ? { status: status as any } : {}),
        scheduledAt: dto.scheduledAt ? new Date(dto.scheduledAt) : match.scheduledAt,
        registrationStart: dto.registrationStart ? new Date(dto.registrationStart) : match.registrationStart,
        registrationEnd: dto.registrationEnd ? new Date(dto.registrationEnd) : match.registrationEnd,
      },
      include: { sport: true },
    });
  }

  async registerPlayer(matchId: string, userId: string) {
    const match = await this.findOne(matchId);

    if ((match.status as string) !== 'REGISTRATION_OPEN') {
      throw new BadRequestException('Match is not currently open for registration');
    }

    if (match.registrationEnd && new Date() > match.registrationEnd) {
      throw new BadRequestException('Match registration deadline has passed');
    }

    const activeRegCount = await this.prisma.matchRegistration.count({
      where: {
        matchId,
        status: { in: ['PENDING', 'APPROVED'] },
      },
    });

    if (activeRegCount >= match.maxPlayers) {
      throw new BadRequestException(`Match registration capacity limit (${match.maxPlayers} players) has been reached`);
    }

    let playerProfile = await this.prisma.playerProfile.findUnique({
      where: { userId },
    });

    if (!playerProfile) {
      playerProfile = await this.prisma.playerProfile.create({
        data: { userId },
      });
    }

    const existingReg = await this.prisma.matchRegistration.findUnique({
      where: {
        matchId_playerId: {
          matchId,
          playerId: playerProfile.id,
        },
      },
    });

    if (existingReg && (existingReg.status as string) !== 'CANCELLED') {
      throw new BadRequestException('Player has already registered for this match');
    }

    if (existingReg && (existingReg.status as string) === 'CANCELLED') {
      return this.prisma.matchRegistration.update({
        where: { id: existingReg.id },
        data: { status: 'PENDING', registeredAt: new Date() },
      });
    }

    const reg = await this.prisma.matchRegistration.create({
      data: {
        matchId,
        playerId: playerProfile.id,
        status: 'PENDING',
      },
    });

    // Notify user & match organizer immediately
    try {
      const matchDateStr = match.scheduledAt ? new Date(match.scheduledAt).toLocaleDateString() : 'Upcoming';
      await this.prisma.notification.create({
        data: {
          userId,
          title: 'Game Registration Confirmed! ⚽',
          message: `You registered for match "${match.title || 'Sports Match'}". Scheduled on: ${matchDateStr}.`,
          type: 'MATCH',
        },
      });
      if (match.organizerId && match.organizerId !== userId) {
        await this.prisma.notification.create({
          data: {
            userId: match.organizerId,
            title: 'New Player Registered Just Now! 👤',
            message: `A player just registered for your match "${match.title || 'Sports Match'}".`,
            type: 'MATCH',
          },
        });
      }
    } catch (_) {}

    return reg;
  }

  async cancelRegistration(matchId: string, userId: string) {
    const playerProfile = await this.prisma.playerProfile.findUnique({
      where: { userId },
    });

    if (!playerProfile) {
      throw new BadRequestException('User does not have an active PlayerProfile');
    }

    const reg = await this.prisma.matchRegistration.findUnique({
      where: {
        matchId_playerId: {
          matchId,
          playerId: playerProfile.id,
        },
      },
    });

    if (!reg) {
      throw new NotFoundException('Registration not found for this match');
    }

    const updated = await this.prisma.matchRegistration.update({
      where: { id: reg.id },
      data: { status: 'CANCELLED' },
    });

    try {
      const match = await this.prisma.match.findUnique({ where: { id: matchId } });
      await this.prisma.notification.create({
        data: {
          userId,
          title: 'Game Registration Cancelled',
          message: `Your registration for match "${match?.title || 'Sports Match'}" has been cancelled.`,
          type: 'MATCH',
        },
      });
      if (match?.organizerId && match.organizerId !== userId) {
        await this.prisma.notification.create({
          data: {
            userId: match.organizerId,
            title: 'Player Cancelled Registration',
            message: `A player cancelled their registration for "${match.title || 'Sports Match'}".`,
            type: 'MATCH',
          },
        });
      }
    } catch (_) {}

    return updated;
  }

  async getRegistrations(matchId: string) {
    await this.findOne(matchId);
    return this.prisma.matchRegistration.findMany({
      where: { matchId },
      include: {
        player: {
          include: {
            user: { select: { id: true, name: true, email: true, mobile: true } },
          },
        },
      },
      orderBy: { registeredAt: 'asc' },
    });
  }

  async updateRegistrationStatus(
    matchId: string,
    registrationId: string,
    status: string,
    userId: string,
    role: Role,
  ) {
    const match = await this.findOne(matchId);

    if (role !== Role.ADMIN && match.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to manage registrations for this match');
    }

    const reg = await this.prisma.matchRegistration.findUnique({
      where: { id: registrationId },
    });

    if (!reg || reg.matchId !== matchId) {
      throw new NotFoundException('Match registration not found');
    }

    return this.prisma.matchRegistration.update({
      where: { id: registrationId },
      data: { status: status as any },
    });
  }

  async addTeamToMatch(matchId: string, teamId: string, userId: string, role: Role) {
    const match = await this.findOne(matchId);

    if (role !== Role.ADMIN && match.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to add teams to this match');
    }

    const team = await this.prisma.team.findUnique({
      where: { id: teamId },
    });

    if (!team) {
      throw new NotFoundException(`Team with ID '${teamId}' not found`);
    }

    if (team.sportId !== match.sportId) {
      throw new BadRequestException('Team sport is incompatible with match sport');
    }

    const existing = await this.prisma.matchTeam.findUnique({
      where: {
        matchId_teamId: { matchId, teamId },
      },
    });

    if (existing) {
      throw new BadRequestException('Team is already assigned to this match');
    }

    return this.prisma.matchTeam.create({
      data: {
        matchId,
        teamId,
        status: 'ASSIGNED',
      },
      include: { team: true },
    });
  }

  async getMatchTeams(matchId: string) {
    await this.findOne(matchId);
    return this.prisma.matchTeam.findMany({
      where: { matchId },
      include: { team: true },
    });
  }

  // 🚨 CRITICAL BUSINESS RULE ENFORCEMENT
  async selectPlayerForMatch(
    matchId: string,
    dto: SelectPlayerDto,
    userId: string,
    role: Role,
  ) {
    const match = await this.findOne(matchId);

    if (role !== Role.ADMIN && match.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to select players for this match');
    }

    // 1. Check match team assignment
    const matchTeam = await this.prisma.matchTeam.findUnique({
      where: {
        matchId_teamId: {
          matchId,
          teamId: dto.teamId,
        },
      },
    });
    if (!matchTeam) {
      throw new BadRequestException('Team is not assigned to this match');
    }

    // 2. Resolve PlayerProfile
    let playerProfile = await this.prisma.playerProfile.findUnique({
      where: { id: dto.playerId },
    });
    if (!playerProfile) {
      playerProfile = await this.prisma.playerProfile.findUnique({
        where: { userId: dto.playerId },
      });
    }
    if (!playerProfile) {
      throw new NotFoundException(`Player profile not found for '${dto.playerId}'`);
    }

    // 3. 🚨 ENFORCE UNREGISTERED PLAYER REJECTION
    const registration = await this.prisma.matchRegistration.findUnique({
      where: {
        matchId_playerId: {
          matchId,
          playerId: playerProfile.id,
        },
      },
    });

    if (!registration) {
      throw new BadRequestException('Player must register for the match before being selected.');
    }

    if ((registration.status as string) !== 'APPROVED') {
      throw new BadRequestException('Player must have an APPROVED registration before being selected.');
    }

    // 4. Check Team Membership
    const teamMember = await this.prisma.teamMember.findUnique({
      where: {
        teamId_playerId: {
          teamId: dto.teamId,
          playerId: playerProfile.id,
        },
      },
    });

    if (!teamMember || (teamMember.status as string) !== 'ACTIVE') {
      throw new BadRequestException('Player is not an active member of the specified team.');
    }

    // 5. Upsert MatchPlayer lineup record
    return this.prisma.matchPlayer.upsert({
      where: {
        matchId_teamId_playerId: {
          matchId,
          teamId: dto.teamId,
          playerId: playerProfile.id,
        },
      },
      update: {
        selectionStatus: (dto.selectionStatus as any) || 'SELECTED',
      },
      create: {
        matchId,
        teamId: dto.teamId,
        playerId: playerProfile.id,
        role: 'PLAYER',
        selectionStatus: (dto.selectionStatus as any) || 'SELECTED',
      },
      include: {
        player: { include: { user: { select: { name: true } } } },
        team: true,
      },
    });
  }

  async assignCaptainOrViceCaptain(
    matchId: string,
    teamId: string,
    dto: AssignCaptainDto,
    userId: string,
    role: Role,
  ) {
    const match = await this.findOne(matchId);

    if (role !== Role.ADMIN && match.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to assign captains for this match');
    }

    let playerProfile = await this.prisma.playerProfile.findUnique({
      where: { id: dto.playerId },
    });
    if (!playerProfile) {
      playerProfile = await this.prisma.playerProfile.findUnique({
        where: { userId: dto.playerId },
      });
    }
    if (!playerProfile) {
      throw new NotFoundException(`Player profile not found for '${dto.playerId}'`);
    }

    // Verify player is selected in match lineup
    const matchPlayer = await this.prisma.matchPlayer.findUnique({
      where: {
        matchId_teamId_playerId: {
          matchId,
          teamId,
          playerId: playerProfile.id,
        },
      },
    });

    if (!matchPlayer || (matchPlayer.selectionStatus as string) !== 'SELECTED') {
      throw new BadRequestException(
        `Player must be selected in the active match lineup before being assigned as ${dto.role}.`,
      );
    }

    // Transaction: Reset existing player with this role to 'PLAYER', then set new role
    return this.prisma.$transaction(async (tx) => {
      // Demote previous captain/vice-captain for this team in this match
      await tx.matchPlayer.updateMany({
        where: {
          matchId,
          teamId,
          role: dto.role as any,
        },
        data: { role: 'PLAYER' },
      });

      // Promote target player
      return tx.matchPlayer.update({
        where: { id: matchPlayer.id },
        data: { role: dto.role as any },
        include: {
          player: { include: { user: { select: { name: true } } } },
          team: true,
        },
      });
    });
  }

  async updateMatchScoreAndResult(
    matchId: string,
    dto: UpdateMatchScoreDto,
    userId: string,
    role: Role,
  ) {
    const match = await this.findOne(matchId);

    if (role !== Role.ADMIN && match.organizerId !== userId && userId !== 'system-organizer') {
      throw new ForbiddenException('You do not have permission to update scores for this match');
    }

    return this.prisma.$transaction(async (tx) => {
      // 1. Update MatchTeam score and result for team1
      await tx.matchTeam.upsert({
        where: {
          matchId_teamId: { matchId, teamId: dto.team1Id },
        },
        update: {
          score: dto.team1Score,
          result: dto.winnerTeamId === dto.team1Id ? 'WIN' : dto.winnerTeamId ? 'LOSS' : 'DRAW',
          status: 'FINISHED',
        },
        create: {
          matchId,
          teamId: dto.team1Id,
          score: dto.team1Score,
          result: dto.winnerTeamId === dto.team1Id ? 'WIN' : dto.winnerTeamId ? 'LOSS' : 'DRAW',
          status: 'FINISHED',
        },
      });

      // 2. Update MatchTeam score and result for team2
      await tx.matchTeam.upsert({
        where: {
          matchId_teamId: { matchId, teamId: dto.team2Id },
        },
        update: {
          score: dto.team2Score,
          result: dto.winnerTeamId === dto.team2Id ? 'WIN' : dto.winnerTeamId ? 'LOSS' : 'DRAW',
          status: 'FINISHED',
        },
        create: {
          matchId,
          teamId: dto.team2Id,
          score: dto.team2Score,
          result: dto.winnerTeamId === dto.team2Id ? 'WIN' : dto.winnerTeamId ? 'LOSS' : 'DRAW',
          status: 'FINISHED',
        },
      });

      // 3. Update Match status
      const updatedMatch = await tx.match.update({
        where: { id: matchId },
        data: {
          status: dto.status || 'COMPLETED',
        },
        include: {
          sport: true,
          matchTeams: { include: { team: true } },
        },
      });

      // 4. Update statistics for selected players
      const selectedPlayers = await tx.matchPlayer.findMany({
        where: { matchId, selectionStatus: 'SELECTED' },
      });

      for (const mp of selectedPlayers) {
        const isWinner = dto.winnerTeamId && mp.teamId === dto.winnerTeamId;
        const isLoss = dto.winnerTeamId && mp.teamId !== dto.winnerTeamId;
        const isDraw = !dto.winnerTeamId;

        await tx.playerStatistic.upsert({
          where: {
            playerId_sportId: { playerId: mp.playerId, sportId: match.sportId },
          },
          update: {
            matchesPlayed: { increment: 1 },
            wins: isWinner ? { increment: 1 } : undefined,
            losses: isLoss ? { increment: 1 } : undefined,
            draws: isDraw ? { increment: 1 } : undefined,
            points: isWinner ? { increment: 3 } : isDraw ? { increment: 1 } : undefined,
          },
          create: {
            playerId: mp.playerId,
            sportId: match.sportId,
            matchesPlayed: 1,
            wins: isWinner ? 1 : 0,
            losses: isLoss ? 1 : 0,
            draws: isDraw ? 1 : 0,
            points: isWinner ? 3 : isDraw ? 1 : 0,
          },
        });
      }

      return updatedMatch;
    });
  }

  async updateStatus(id: string, status: string) {
    const match = await this.prisma.match.findUnique({ where: { id } });
    if (!match) {
      throw new NotFoundException(`Match with ID '${id}' not found`);
    }

    return this.prisma.match.update({
      where: { id },
      data: { status: status as any },
      include: {
        sport: true,
        organizer: { select: { id: true, name: true, role: true } },
      },
    });
  }

  async remove(id: string) {
    const match = await this.prisma.match.findUnique({ where: { id } });
    if (!match) {
      throw new NotFoundException(`Match with ID '${id}' not found`);
    }

    await this.prisma.matchPlayer.deleteMany({ where: { matchId: id } }).catch(() => null);
    await this.prisma.matchTeam.deleteMany({ where: { matchId: id } }).catch(() => null);
    await this.prisma.matchRegistration.deleteMany({ where: { matchId: id } }).catch(() => null);

    return this.prisma.match.delete({ where: { id } });
  }
}
