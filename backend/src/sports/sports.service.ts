import {
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateSportDto } from './dto/create-sport.dto';
import { UpdateSportDto } from './dto/update-sport.dto';

@Injectable()
export class SportsService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll(
    search?: string,
    activeOnly = true,
    page = 1,
    limit = 20,
  ) {
    const skip = (page - 1) * limit;

    const where: any = {};
    if (activeOnly) {
      where.isActive = true;
    }
    if (search) {
      where.OR = [
        { name: { contains: search } },
        { slug: { contains: search } },
        { description: { contains: search } },
      ];
    }

    const [data, total] = await Promise.all([
      this.prisma.sport.findMany({
        where,
        skip,
        take: limit,
        include: {
          gameRules: {
            where: { isActive: true },
            orderBy: { displayOrder: 'asc' },
          },
          achievements: {
            where: { isActive: true },
          },
        },
        orderBy: { name: 'asc' },
      }),
      this.prisma.sport.count({ where }),
    ]);

    const totalPages = Math.ceil(total / limit) || 1;

    return {
      data,
      meta: {
        page,
        limit,
        total,
        totalPages,
      },
    };
  }

  async findOne(identifier: string) {
    const sport = await this.prisma.sport.findFirst({
      where: {
        OR: [{ id: identifier }, { slug: identifier }],
      },
      include: {
        gameRules: {
          where: { isActive: true },
          orderBy: { displayOrder: 'asc' },
        },
        achievements: {
          where: { isActive: true },
        },
      },
    });

    if (!sport) {
      throw new NotFoundException(`Sport with identifier '${identifier}' not found`);
    }

    return sport;
  }

  async create(dto: CreateSportDto) {
    const existingName = await this.prisma.sport.findUnique({
      where: { name: dto.name },
    });
    if (existingName) {
      throw new BadRequestException(`Sport with name '${dto.name}' already exists`);
    }

    const existingSlug = await this.prisma.sport.findUnique({
      where: { slug: dto.slug },
    });
    if (existingSlug) {
      throw new BadRequestException(`Sport with slug '${dto.slug}' already exists`);
    }

    return this.prisma.sport.create({
      data: dto,
    });
  }

  async update(id: string, dto: UpdateSportDto) {
    await this.findOne(id); // Ensure existence

    if (dto.name) {
      const existingName = await this.prisma.sport.findFirst({
        where: { name: dto.name, NOT: { id } },
      });
      if (existingName) {
        throw new BadRequestException(`Sport name '${dto.name}' is already taken`);
      }
    }

    if (dto.slug) {
      const existingSlug = await this.prisma.sport.findFirst({
        where: { slug: dto.slug, NOT: { id } },
      });
      if (existingSlug) {
        throw new BadRequestException(`Sport slug '${dto.slug}' is already taken`);
      }
    }

    return this.prisma.sport.update({
      where: { id },
      data: dto,
    });
  }

  async remove(id: string) {
    await this.findOne(id);
    return this.prisma.sport.update({
      where: { id },
      data: { isActive: false },
    });
  }
}
