import {
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { AchievementEngineService } from './achievement-engine.service';
import { CreateAchievementDto } from './dto/create-achievement.dto';
import { UpdateAchievementDto } from './dto/update-achievement.dto';

import { NotificationsService } from '../notifications/notifications.service';

@Injectable()
export class AchievementsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly engineService: AchievementEngineService,
    private readonly notificationsService: NotificationsService,
  ) {}

  async findAll(sportId?: string, criteriaType?: string, activeOnly = true) {
    return this.prisma.achievement.findMany({
      where: {
        ...(activeOnly ? { isActive: true } : {}),
        ...(sportId ? { sportId } : {}),
        ...(criteriaType ? { criteriaType } : {}),
      },
      include: {
        sport: true,
      },
      orderBy: { name: 'asc' },
    });
  }

  async findOne(id: string) {
    const achievement = await this.prisma.achievement.findUnique({
      where: { id },
      include: {
        sport: true,
      },
    });

    if (!achievement) {
      throw new NotFoundException(`Achievement with ID '${id}' not found`);
    }

    return achievement;
  }

  async create(dto: CreateAchievementDto) {
    if (dto.sportId) {
      const sport = await this.prisma.sport.findUnique({
        where: { id: dto.sportId },
      });
      if (!sport) {
        throw new BadRequestException(`Sport with ID '${dto.sportId}' does not exist`);
      }
    }

    return this.prisma.achievement.create({
      data: {
        sportId: dto.sportId || null,
        name: dto.name,
        description: dto.description,
        icon: dto.icon || null,
        criteriaType: dto.criteriaType,
        criteriaValue: dto.criteriaValue || 1,
      },
    });
  }

  async update(id: string, dto: UpdateAchievementDto) {
    await this.findOne(id);
    return this.prisma.achievement.update({
      where: { id },
      data: dto,
    });
  }

  async remove(id: string) {
    await this.findOne(id);
    return this.prisma.achievement.update({
      where: { id },
      data: { isActive: false },
    });
  }

  async claimAchievement(userId: string, achievementId: string) {
    let playerProfile = await this.prisma.playerProfile.findUnique({
      where: { userId },
    });

    if (!playerProfile) {
      playerProfile = await this.prisma.playerProfile.create({
        data: { userId },
      });
    }

    const achievement = await this.findOne(achievementId);
    if (!achievement.isActive) {
      throw new BadRequestException('Achievement is inactive and cannot be claimed');
    }

    // Check duplicate claim
    const existingClaim = await this.prisma.playerAchievement.findUnique({
      where: {
        playerId_achievementId: {
          playerId: playerProfile.id,
          achievementId,
        },
      },
    });

    if (existingClaim) {
      throw new BadRequestException('Achievement has already been claimed by this player');
    }

    // Evaluate eligibility using engine
    const evaluation = await this.engineService.evaluateEligibility(
      playerProfile.id,
      achievementId,
    );

    if (!evaluation.eligible) {
      throw new BadRequestException(
        evaluation.reason || 'Player does not meet the eligibility requirements for this achievement',
      );
    }

    const claim = await this.prisma.playerAchievement.create({
      data: {
        playerId: playerProfile.id,
        achievementId,
        progress: evaluation.progress,
      },
      include: {
        achievement: {
          include: { sport: true },
        },
      },
    });

    await this.notificationsService.createNotification({
      userId: playerProfile.userId,
      title: 'Achievement Unlocked!',
      message: `Congratulations! You unlocked the '${achievement.name}' achievement.`,
      type: 'ACHIEVEMENT_UPDATE',
      metadata: { achievementId, claimId: claim.id },
    }).catch(() => null);

    return claim;
  }

  async getPlayerAchievements(playerIdOrUserId: string) {
    let playerProfile = await this.prisma.playerProfile.findUnique({
      where: { userId: playerIdOrUserId },
    });

    if (!playerProfile) {
      playerProfile = await this.prisma.playerProfile.findUnique({
        where: { id: playerIdOrUserId },
      });
    }

    if (!playerProfile) {
      throw new NotFoundException('Player profile not found');
    }

    return this.prisma.playerAchievement.findMany({
      where: { playerId: playerProfile.id },
      include: {
        achievement: {
          include: { sport: true },
        },
      },
      orderBy: { claimedAt: 'desc' },
    });
  }
}
