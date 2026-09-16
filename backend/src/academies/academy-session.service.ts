import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateAcademySessionDto } from './dto/academy-session.dto';
import { UpdateAcademySessionDto } from './dto/update-academy-session.dto';
import { Role } from '@prisma/client';

@Injectable()
export class AcademySessionService {
  constructor(private readonly prisma: PrismaService) {}

  async createSession(
    academyId: string,
    userId: string,
    userRole: Role,
    dto: CreateAcademySessionDto,
  ) {
    const academy = await this.prisma.academy.findUnique({
      where: { id: academyId },
    });
    if (!academy) {
      throw new NotFoundException(`Academy with ID '${academyId}' not found`);
    }

    if (userRole !== Role.ADMIN && academy.ownerId !== userId) {
      throw new ForbiddenException('You do not have permission to manage sessions for this academy');
    }

    const academySport = await this.prisma.academySport.findUnique({
      where: {
        academyId_sportId: { academyId, sportId: dto.sportId },
      },
    });
    if (!academySport) {
      throw new BadRequestException('The academy does not support this sport');
    }

    if (dto.startTime >= dto.endTime) {
      throw new BadRequestException('Session start time must be before end time');
    }

    let resolvedCoachId: string | null = null;
    if (dto.coachId) {
      let coachProfile = await this.prisma.coachProfile.findUnique({
        where: { id: dto.coachId },
      });
      if (!coachProfile) {
        coachProfile = await this.prisma.coachProfile.findUnique({
          where: { userId: dto.coachId },
        });
      }
      if (!coachProfile) {
        throw new NotFoundException(`Coach profile not found for '${dto.coachId}'`);
      }

      const academyCoach = await this.prisma.academyCoach.findUnique({
        where: {
          academyId_coachId: {
            academyId,
            coachId: coachProfile.id,
          },
        },
      });

      if (!academyCoach || academyCoach.status !== 'ACTIVE') {
        throw new BadRequestException('The assigned coach is not an active coach at this academy');
      }

      resolvedCoachId = coachProfile.id;
    }

    return this.prisma.academySession.create({
      data: {
        academyId,
        sportId: dto.sportId,
        coachId: resolvedCoachId,
        title: dto.title,
        description: dto.description || null,
        dayOfWeek: dto.dayOfWeek.toUpperCase(),
        startTime: dto.startTime,
        endTime: dto.endTime,
        durationMinutes: dto.durationMinutes || 60,
        capacity: dto.capacity || 20,
        price: dto.price || 0.0,
      },
      include: {
        sport: true,
        coach: { include: { user: { select: { name: true } } } },
      },
    });
  }

  async getSessions(academyId: string) {
    return this.prisma.academySession.findMany({
      where: { academyId, isActive: true },
      include: {
        sport: true,
        coach: { include: { user: { select: { name: true, email: true } } } },
      },
      orderBy: { startTime: 'asc' },
    });
  }

  async updateSession(
    academyId: string,
    sessionId: string,
    userId: string,
    userRole: Role,
    dto: UpdateAcademySessionDto,
  ) {
    const session = await this.prisma.academySession.findUnique({
      where: { id: sessionId },
    });
    if (!session || session.academyId !== academyId) {
      throw new NotFoundException(`Academy session '${sessionId}' not found for academy '${academyId}'`);
    }

    const academy = await this.prisma.academy.findUnique({
      where: { id: academyId },
    });
    if (!academy) {
      throw new NotFoundException(`Academy with ID '${academyId}' not found`);
    }

    if (userRole !== Role.ADMIN && academy.ownerId !== userId) {
      throw new ForbiddenException('You do not have permission to manage sessions for this academy');
    }

    if (dto.startTime && dto.endTime && dto.startTime >= dto.endTime) {
      throw new BadRequestException('Session start time must be before end time');
    }

    return this.prisma.academySession.update({
      where: { id: sessionId },
      data: {
        ...(dto.title !== undefined ? { title: dto.title } : {}),
        ...(dto.description !== undefined ? { description: dto.description } : {}),
        ...(dto.dayOfWeek !== undefined ? { dayOfWeek: dto.dayOfWeek.toUpperCase() } : {}),
        ...(dto.startTime !== undefined ? { startTime: dto.startTime } : {}),
        ...(dto.endTime !== undefined ? { endTime: dto.endTime } : {}),
        ...(dto.durationMinutes !== undefined ? { durationMinutes: dto.durationMinutes } : {}),
        ...(dto.capacity !== undefined ? { capacity: dto.capacity } : {}),
        ...(dto.price !== undefined ? { price: dto.price } : {}),
        ...(dto.coachId !== undefined ? { coachId: dto.coachId } : {}),
      },
    });
  }

  async removeSession(
    academyId: string,
    sessionId: string,
    userId: string,
    userRole: Role,
  ) {
    const session = await this.prisma.academySession.findUnique({
      where: { id: sessionId },
    });
    if (!session || session.academyId !== academyId) {
      throw new NotFoundException(`Academy session '${sessionId}' not found for academy '${academyId}'`);
    }

    const academy = await this.prisma.academy.findUnique({
      where: { id: academyId },
    });
    if (!academy) {
      throw new NotFoundException(`Academy with ID '${academyId}' not found`);
    }

    if (userRole !== Role.ADMIN && academy.ownerId !== userId) {
      throw new ForbiddenException('You do not have permission to manage sessions for this academy');
    }

    return this.prisma.academySession.update({
      where: { id: sessionId },
      data: { isActive: false },
    });
  }
}
