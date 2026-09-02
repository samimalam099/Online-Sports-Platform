import {
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateGameRuleDto } from './dto/create-game-rule.dto';
import { UpdateGameRuleDto } from './dto/update-game-rule.dto';

@Injectable()
export class GameRulesService {
  constructor(private readonly prisma: PrismaService) {}

  async findBySport(sportId: string, ruleType?: string) {
    const sport = await this.prisma.sport.findUnique({
      where: { id: sportId },
    });
    if (!sport) {
      throw new NotFoundException(`Sport with ID '${sportId}' not found`);
    }

    return this.prisma.gameRule.findMany({
      where: {
        sportId,
        isActive: true,
        ...(ruleType ? { ruleType } : {}),
      },
      include: {
        sport: true,
      },
      orderBy: { displayOrder: 'asc' },
    });
  }

  async findOne(id: string) {
    const rule = await this.prisma.gameRule.findUnique({
      where: { id },
      include: {
        sport: true,
      },
    });

    if (!rule) {
      throw new NotFoundException(`Game rule with ID '${id}' not found`);
    }

    return rule;
  }

  async create(dto: CreateGameRuleDto) {
    if (!dto.sportId) {
      throw new BadRequestException('sportId is required to create a game rule');
    }

    const sport = await this.prisma.sport.findUnique({
      where: { id: dto.sportId },
    });
    if (!sport) {
      throw new BadRequestException(`Sport with ID '${dto.sportId}' does not exist`);
    }

    return this.prisma.gameRule.create({
      data: {
        sportId: dto.sportId,
        title: dto.title,
        description: dto.description,
        ruleType: dto.ruleType || 'GENERAL',
        displayOrder: dto.displayOrder || 0,
        isActive: dto.isActive !== undefined ? dto.isActive : true,
      },
    });
  }

  async update(id: string, dto: UpdateGameRuleDto) {
    await this.findOne(id);

    if (dto.sportId) {
      const sport = await this.prisma.sport.findUnique({
        where: { id: dto.sportId },
      });
      if (!sport) {
        throw new BadRequestException(`Sport with ID '${dto.sportId}' does not exist`);
      }
    }

    return this.prisma.gameRule.update({
      where: { id },
      data: dto,
    });
  }

  async remove(id: string) {
    await this.findOne(id);
    return this.prisma.gameRule.update({
      where: { id },
      data: { isActive: false },
    });
  }
}
