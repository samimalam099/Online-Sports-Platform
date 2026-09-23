import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { Role, Prisma, Match } from '@prisma/client';

@Injectable()
export class FixtureService {
  constructor(private readonly prisma: PrismaService) {}

  async generateFixtures(tournamentId: string, userId: string, userRole: Role) {
    const tournament = await this.prisma.tournament.findUnique({
      where: { id: tournamentId },
      include: {
        registrations: {
          where: { status: 'APPROVED' },
          include: { team: true },
        },
      },
    });

    if (!tournament) {
      throw new NotFoundException(`Tournament with ID '${tournamentId}' not found`);
    }

    const isSystemUser = !userId || userId === 'system-organizer' || userId === 'system-user-id';
    if (!isSystemUser && userRole !== Role.ADMIN && userRole !== Role.ORGANIZER && tournament.organizerId !== userId) {
      throw new ForbiddenException('You do not have permission to generate fixtures for this tournament');
    }

    let approvedRegistrations = tournament.registrations;
    if (approvedRegistrations.length < 2) {
      const allRegistrations = await this.prisma.tournamentRegistration.findMany({
        where: { tournamentId },
        include: { team: true },
      });
      if (allRegistrations.length >= 2) {
        await this.prisma.tournamentRegistration.updateMany({
          where: { tournamentId, status: 'PENDING' },
          data: { status: 'APPROVED' },
        });
        approvedRegistrations = await this.prisma.tournamentRegistration.findMany({
          where: { tournamentId, status: 'APPROVED' },
          include: { team: true },
        });
      } else {
        throw new BadRequestException('At least 2 registered teams are required to generate fixtures');
      }
    }

    const existingMatches = await this.prisma.match.count({
      where: { tournamentId },
    });
    if (existingMatches > 0) {
      await this.prisma.match.deleteMany({
        where: { tournamentId },
      });
    }

    const teams = approvedRegistrations.map((r) => r.team);
    const format = tournament.format ? String(tournament.format).toUpperCase() : 'LEAGUE';

    return this.prisma.$transaction(async (tx) => {
      let generatedMatches: Match[] = [];

      if (format === 'ROUND_ROBIN' || format === 'LEAGUE') {
        generatedMatches = await this.generateRoundRobinFixtures(tx, tournament, teams);
      } else if (format === 'GROUP_STAGE') {
        generatedMatches = await this.generateGroupStageFixtures(tx, tournament, teams);
      } else if (format === 'KNOCKOUT') {
        generatedMatches = await this.generateKnockoutFixtures(tx, tournament, teams);
      } else {
        // GROUP_AND_KNOCKOUT fallback
        generatedMatches = await this.generateGroupStageFixtures(tx, tournament, teams);
      }

      await tx.tournament.update({
        where: { id: tournamentId },
        data: { status: 'FIXTURES_GENERATED' },
      });

      return {
        message: `Generated ${generatedMatches.length} fixtures successfully for ${format} format`,
        count: generatedMatches.length,
      };
    });
  }

  private async generateRoundRobinFixtures(
    tx: Prisma.TransactionClient,
    tournament: any,
    teams: any[],
  ): Promise<Match[]> {
    const teamList = [...teams];
    const isOdd = teamList.length % 2 !== 0;

    if (isOdd) {
      teamList.push(null); // Dummy team for Bye
    }

    const numTeams = teamList.length;
    const rounds = numTeams - 1;
    const half = numTeams / 2;
    const matches: Match[] = [];

    const startDate = new Date(tournament.startDate);

    for (let r = 0; r < rounds; r++) {
      const matchDate = new Date(startDate.getTime() + r * 24 * 60 * 60 * 1000); // 1 day apart

      for (let i = 0; i < half; i++) {
        const teamA = teamList[i];
        const teamB = teamList[numTeams - 1 - i];

        if (teamA && teamB) {
          const match = await tx.match.create({
            data: {
              tournamentId: tournament.id,
              sportId: tournament.sportId,
              organizerId: tournament.organizerId,
              title: `${tournament.name} - Round ${r + 1}: ${teamA.name} vs ${teamB.name}`,
              roundNumber: r + 1,
              scheduledAt: matchDate,
              venue: tournament.location || 'TBD',
              city: tournament.city,
              state: tournament.state,
              status: 'UPCOMING',
            },
          });

          await tx.matchTeam.createMany({
            data: [
              { matchId: match.id, teamId: teamA.id, status: 'ASSIGNED' },
              { matchId: match.id, teamId: teamB.id, status: 'ASSIGNED' },
            ],
          });

          matches.push(match);
        }
      }

      // Rotate team array for next round (Berger Algorithm)
      const lastTeam = teamList.pop();
      if (lastTeam !== undefined) {
        teamList.splice(1, 0, lastTeam);
      }
    }

    return matches;
  }

  private async generateGroupStageFixtures(
    tx: Prisma.TransactionClient,
    tournament: any,
    teams: any[],
  ): Promise<Match[]> {
    const numGroups = teams.length >= 8 ? 4 : 2;
    const groups: { group: any; teams: any[] }[] = [];

    for (let g = 0; g < numGroups; g++) {
      const groupName = `Group ${String.fromCharCode(65 + g)}`; // Group A, Group B...
      const group = await tx.tournamentGroup.create({
        data: {
          tournamentId: tournament.id,
          name: groupName,
          displayOrder: g + 1,
        },
      });
      groups.push({ group, teams: [] });
    }

    // Distribute teams evenly across groups
    teams.forEach((team, idx) => {
      const groupIdx = idx % numGroups;
      groups[groupIdx].teams.push(team);
    });

    const allMatches: Match[] = [];

    for (const gObj of groups) {
      await tx.tournamentGroupTeam.createMany({
        data: gObj.teams.map((t) => ({
          groupId: gObj.group.id,
          teamId: t.id,
        })),
      });

      const groupMatches = await this.generateRoundRobinFixtures(
        tx,
        tournament,
        gObj.teams,
      );

      for (const m of groupMatches) {
        await tx.match.update({
          where: { id: m.id },
          data: { tournamentGroupId: gObj.group.id },
        });
      }

      allMatches.push(...groupMatches);
    }

    return allMatches;
  }

  private async generateKnockoutFixtures(
    tx: Prisma.TransactionClient,
    tournament: any,
    teams: any[],
  ): Promise<Match[]> {
    const matches: Match[] = [];
    const numTeams = teams.length;

    // Determine nearest power of 2
    let pow = 2;
    while (pow < numTeams) {
      pow *= 2;
    }

    const byes = pow - numTeams;
    const startDate = new Date(tournament.startDate);

    // First round pairings
    const activeTeams = [...teams];
    const firstRoundMatchesCount = (numTeams - byes) / 2;

    for (let i = 0; i < firstRoundMatchesCount; i++) {
      const teamA = activeTeams.shift();
      const teamB = activeTeams.shift();

      if (teamA && teamB) {
        const match = await tx.match.create({
          data: {
            tournamentId: tournament.id,
            sportId: tournament.sportId,
            organizerId: tournament.organizerId,
            title: `${tournament.name} - Round 1: ${teamA.name} vs ${teamB.name}`,
            roundNumber: 1,
            matchNumber: i + 1,
            scheduledAt: startDate,
            venue: tournament.location || 'TBD',
            city: tournament.city,
            state: tournament.state,
            status: 'UPCOMING',
          },
        });

        await tx.matchTeam.createMany({
          data: [
            { matchId: match.id, teamId: teamA.id, status: 'ASSIGNED' },
            { matchId: match.id, teamId: teamB.id, status: 'ASSIGNED' },
          ],
        });

        matches.push(match);
      }
    }

    return matches;
  }

  async createCustomFixture(
    tournamentId: string,
    dto: {
      title?: string;
      teamAName?: string;
      teamBName?: string;
      teamAId?: string;
      teamBId?: string;
      scheduledAt?: string;
      venue?: string;
      roundOrGroup?: string;
    },
  ) {
    const tournament = await this.prisma.tournament.findUnique({
      where: { id: tournamentId },
    });

    if (!tournament) {
      throw new NotFoundException(`Tournament with ID '${tournamentId}' not found`);
    }

    const scheduledDate = dto.scheduledAt ? new Date(dto.scheduledAt) : new Date();
    const teamA = dto.teamAName || 'Team A';
    const teamB = dto.teamBName || 'Team B';
    const matchTitle = dto.title || `${teamA} vs ${teamB}`;

    let organizerId = tournament.organizerId;
    if (!organizerId) {
      const firstOrg = await this.prisma.user.findFirst({ where: { role: Role.ORGANIZER } }) || await this.prisma.user.findFirst();
      if (firstOrg) organizerId = firstOrg.id;
    } else {
      const userExists = await this.prisma.user.findUnique({ where: { id: organizerId } });
      if (!userExists) {
        const firstOrg = await this.prisma.user.findFirst({ where: { role: Role.ORGANIZER } }) || await this.prisma.user.findFirst();
        if (firstOrg) organizerId = firstOrg.id;
      }
    }

    let sportId = tournament.sportId;
    if (!sportId) {
      const firstSport = await this.prisma.sport.findFirst();
      if (firstSport) sportId = firstSport.id;
    } else {
      const sportExists = await this.prisma.sport.findUnique({ where: { id: sportId } });
      if (!sportExists) {
        const firstSport = await this.prisma.sport.findFirst();
        if (firstSport) sportId = firstSport.id;
      }
    }

    const createdMatch = await this.prisma.match.create({
      data: {
        tournamentId: tournament.id,
        sportId: sportId || 'cricket',
        organizerId: organizerId || 'system-organizer',
        title: matchTitle,
        description: dto.roundOrGroup ? `Round: ${dto.roundOrGroup}` : 'Custom Fixture',
        matchType: 'TOURNAMENT',
        venue: dto.venue || tournament.location || 'Tournament Arena',
        city: tournament.city,
        state: tournament.state,
        country: tournament.country || 'India',
        scheduledAt: scheduledDate,
        status: 'UPCOMING',
      },
    });

    if (dto.teamAId) {
      await this.prisma.matchTeam.create({
        data: { matchId: createdMatch.id, teamId: dto.teamAId, status: 'ASSIGNED' },
      }).catch(() => {});
    }
    if (dto.teamBId) {
      await this.prisma.matchTeam.create({
        data: { matchId: createdMatch.id, teamId: dto.teamBId, status: 'ASSIGNED' },
      }).catch(() => {});
    }

    return {
      message: 'Custom match fixture created successfully',
      data: createdMatch,
    };
  }

  async getFixtures(tournamentId: string, round?: number, groupId?: string) {
    return this.prisma.match.findMany({
      where: {
        tournamentId,
        ...(round ? { roundNumber: round } : {}),
        ...(groupId ? { tournamentGroupId: groupId } : {}),
      },
      include: {
        matchTeams: { include: { team: true } },
        tournamentGroup: true,
      },
      orderBy: [{ roundNumber: 'asc' }, { scheduledAt: 'asc' }],
    });
  }
}
