import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { Role } from '@prisma/client';

@Injectable()
export class TournamentRegistrationService {
  constructor(private readonly prisma: PrismaService) {}

  async registerTeam(tournamentId: string, teamId: string, userId: string, userRole: Role) {
    const tournament = await this.prisma.tournament.findUnique({
      where: { id: tournamentId },
    });

    if (!tournament) {
      throw new NotFoundException(`Tournament with ID '${tournamentId}' not found`);
    }

    if ((tournament.status as string) !== 'REGISTRATION_OPEN') {
      throw new BadRequestException('Tournament registration is not currently open');
    }

    if (tournament.registrationEnd && new Date() > tournament.registrationEnd) {
      throw new BadRequestException('Tournament registration deadline has passed');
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
            members: {
              where: { status: 'ACTIVE' },
              include: {
                player: {
                  include: { user: { select: { id: true, name: true } } },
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
  ) {
    const tournament = await this.prisma.tournament.findUnique({
      where: { id: tournamentId },
    });

    if (!tournament) {
      throw new NotFoundException(`Tournament with ID '${tournamentId}' not found`);
    }

    if (userRole !== Role.ADMIN && tournament.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to manage registrations for this tournament');
    }

    const reg = await this.prisma.tournamentRegistration.findUnique({
      where: { id: registrationId },
    });

    if (!reg || reg.tournamentId !== tournamentId) {
      throw new NotFoundException('Tournament registration not found');
    }

    // Capacity limit check in database transaction upon approval
    if (status === 'APPROVED') {
      return this.prisma.$transaction(async (tx) => {
        const approvedCount = await tx.tournamentRegistration.count({
          where: { tournamentId, status: 'APPROVED' },
        });

        if (approvedCount >= tournament.maxTeams) {
          throw new BadRequestException(
            `Tournament maximum capacity (${tournament.maxTeams} teams) reached. Cannot approve more registrations.`,
          );
        }

        return tx.tournamentRegistration.update({
          where: { id: registrationId },
          data: { status: 'APPROVED', approvedAt: new Date() },
          include: { team: true },
        });
      });
    }

    return this.prisma.tournamentRegistration.update({
      where: { id: registrationId },
      data: {
        status,
        ...(status === 'REJECTED' ? { rejectedAt: new Date() } : {}),
      },
      include: { team: true },
    });
  }
}
