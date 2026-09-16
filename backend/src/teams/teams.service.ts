import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateTeamDto } from './dto/create-team.dto';
import { UpdateTeamDto } from './dto/update-team.dto';
import { NotificationsService } from '../notifications/notifications.service';
import { Role } from '@prisma/client';

@Injectable()
export class TeamsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
  ) {}

  async create(organizerId: string, dto: CreateTeamDto) {
    const sport = await this.prisma.sport.findUnique({
      where: { id: dto.sportId },
    });
    if (!sport) {
      throw new BadRequestException(`Sport with ID '${dto.sportId}' not found`);
    }

    return this.prisma.team.create({
      data: {
        name: dto.name,
        sportId: dto.sportId,
        organizerId,
        logo: dto.logo || null,
        description: dto.description || null,
        city: dto.city || null,
        state: dto.state || null,
        country: dto.country || null,
      },
      include: {
        sport: true,
        organizer: {
          select: { id: true, name: true, email: true, role: true },
        },
      },
    });
  }

  async findAll(sportId?: string, city?: string, search?: string, page = 1, limit = 20) {
    const skip = (page - 1) * limit;

    const where: any = {};
    if (sportId) where.sportId = sportId;
    if (city) where.city = { contains: city };
    if (search) {
      where.OR = [
        { name: { contains: search } },
        { description: { contains: search } },
      ];
    }

    const [data, total] = await Promise.all([
      this.prisma.team.findMany({
        where,
        skip,
        take: limit,
        include: {
          sport: true,
          organizer: { select: { id: true, name: true, role: true } },
          members: {
            where: { status: 'ACTIVE' },
            include: {
              player: {
                include: {
                  user: { select: { id: true, name: true, email: true } },
                },
              },
            },
          },
        },
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.team.count({ where }),
    ]);

    const totalPages = Math.ceil(total / limit) || 1;

    return {
      data,
      meta: { page, limit, total, totalPages },
    };
  }

  async findOne(id: string) {
    const team = await this.prisma.team.findUnique({
      where: { id },
      include: {
        sport: true,
        organizer: {
          select: { id: true, name: true, email: true, role: true },
        },
        members: {
          where: { status: 'ACTIVE' },
          include: {
            player: {
              include: {
                user: { select: { id: true, name: true, email: true, mobile: true } },
              },
            },
          },
        },
      },
    });

    if (!team) {
      throw new NotFoundException(`Team with ID '${id}' not found`);
    }

    return team;
  }

  async update(id: string, userId: string, role: Role, dto: UpdateTeamDto) {
    const team = await this.findOne(id);

    if (role !== Role.ADMIN && team.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to manage this team');
    }

    if (dto.sportId) {
      const sport = await this.prisma.sport.findUnique({
        where: { id: dto.sportId },
      });
      if (!sport) {
        throw new BadRequestException(`Sport with ID '${dto.sportId}' not found`);
      }
    }

    return this.prisma.team.update({
      where: { id },
      data: dto,
      include: { sport: true },
    });
  }

  async remove(id: string, userId: string, role: Role) {
    const team = await this.findOne(id);

    if (role !== Role.ADMIN && team.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to delete this team');
    }

    return this.prisma.team.delete({
      where: { id },
    });
  }

  async addMember(teamId: string, userId: string, role: Role, playerId: string) {
    const team = await this.findOne(teamId);

    if (role !== Role.ADMIN && team.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to add members to this team');
    }

    let playerProfile = await this.prisma.playerProfile.findUnique({
      where: { id: playerId },
    });

    if (!playerProfile) {
      playerProfile = await this.prisma.playerProfile.findUnique({
        where: { userId: playerId },
      });
    }

    if (!playerProfile) {
      throw new NotFoundException(`Player profile not found for '${playerId}'`);
    }

    const currentMemberCount = await this.prisma.teamMember.count({
      where: { teamId, status: 'ACTIVE' },
    });
    const maxAllowed = (team.sport?.maxPlayers || 22) + (team.sport?.substitutes || 5);
    if (currentMemberCount >= maxAllowed) {
      throw new BadRequestException(
        `Team has reached maximum player capacity (${maxAllowed} players including substitutes) for this sport`,
      );
    }

    const existingMember = await this.prisma.teamMember.findUnique({
      where: {
        teamId_playerId: {
          teamId,
          playerId: playerProfile.id,
        },
      },
    });

    if (existingMember && existingMember.status === 'ACTIVE') {
      throw new BadRequestException('Player is already an active member of this team');
    }

    if (existingMember && existingMember.status !== 'ACTIVE') {
      return this.prisma.teamMember.update({
        where: { id: existingMember.id },
        data: { status: 'ACTIVE', joinedAt: new Date() },
        include: {
          player: {
            include: { user: { select: { id: true, name: true, email: true } } },
          },
        },
      });
    }

    const teamMember = await this.prisma.teamMember.create({
      data: {
        teamId,
        playerId: playerProfile.id,
        status: 'ACTIVE',
      },
      include: {
        player: {
          include: { user: { select: { id: true, name: true, email: true } } },
        },
      },
    });

    await this.notificationsService.createNotification({
      userId: playerProfile.userId,
      title: 'Added to Team Roster',
      message: `You have been added to team '${team.name}'.`,
      type: 'TEAM_INVITATION',
      metadata: { teamId, memberId: teamMember.id },
    }).catch(() => null);

    return teamMember;
  }

  async removeMember(teamId: string, userId: string, role: Role, playerId: string) {
    const team = await this.findOne(teamId);

    if (role !== Role.ADMIN && team.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to remove members from this team');
    }

    let playerProfile = await this.prisma.playerProfile.findUnique({
      where: { id: playerId },
    });

    if (!playerProfile) {
      playerProfile = await this.prisma.playerProfile.findUnique({
        where: { userId: playerId },
      });
    }

    if (!playerProfile) {
      throw new NotFoundException(`Player profile not found for '${playerId}'`);
    }

    const member = await this.prisma.teamMember.findUnique({
      where: {
        teamId_playerId: {
          teamId,
          playerId: playerProfile.id,
        },
      },
    });

    if (!member || member.status !== 'ACTIVE') {
      throw new BadRequestException('Player is not an active member of this team');
    }

    return this.prisma.teamMember.update({
      where: { id: member.id },
      data: { status: 'INACTIVE' },
    });
  }
}
