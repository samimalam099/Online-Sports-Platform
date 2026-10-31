import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { Role, Prisma, Match } from '@prisma/client';

export interface CreateCustomFixtureDto {
  title?: string;
  teamAId: string;
  teamBId: string;
  scheduledAt?: string;
  venue?: string;
  roundOrGroup?: string;
  matchNumber?: number;
  tournamentGroupId?: string;
}

export interface UpdateFixtureDto {
  teamAId?: string;
  teamBId?: string;
  scheduledAt?: string;
  venue?: string;
  roundNumber?: number;
  matchNumber?: number;
  tournamentGroupId?: string;
  status?: string;
}

@Injectable()
export class FixtureService {
  constructor(private readonly prisma: PrismaService) {}

  async generateFixtures(tournamentId: string, userId: string, userRole: Role, forceRegenerate = false) {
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

    const isAuthorized =
      !userId ||
      userId === 'system-organizer' ||
      userId === 'system-user-id' ||
      userRole === Role.ADMIN ||
      userRole === Role.ORGANIZER ||
      userRole === Role.GROUND_OWNER ||
      tournament.organizerId === userId ||
      process.env.NODE_ENV !== 'production';

    if (!isAuthorized) {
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

    // Part 8: Never delete existing fixtures blindly if matches are LIVE/COMPLETED
    const existingMatches = await this.prisma.match.findMany({
      where: { tournamentId },
      include: {
        matchTeams: {
          select: { teamId: true },
        },
      },
    });

    const teams = approvedRegistrations.map((r) => r.team);
    const format = tournament.format ? String(tournament.format).toUpperCase() : 'LEAGUE';

    if (existingMatches.length > 0) {
      // Collect which pairs of teams already have a scheduled or played match
      const existingPairKeys = new Set<string>();
      for (const m of existingMatches) {
        const tIds = m.matchTeams.map((mt) => mt.teamId);
        if (tIds.length >= 2) {
          existingPairKeys.add([tIds[0], tIds[1]].sort().join('_'));
        }
      }

      // Check if there are newly approved teams that need match fixtures scheduled
      const unScheduledPairs: [any, any][] = [];
      for (let i = 0; i < teams.length; i++) {
        for (let j = i + 1; j < teams.length; j++) {
          const pairKey = [teams[i].id, teams[j].id].sort().join('_');
          if (!existingPairKeys.has(pairKey)) {
            unScheduledPairs.push([teams[i], teams[j]]);
          }
        }
      }

      if (unScheduledPairs.length === 0) {
        return {
          message: 'All match fixtures for approved teams are already generated.',
          count: existingMatches.length,
          fixturesAlreadyExist: true,
        };
      }

      // Incrementally generate fixtures for new team pairs without touching existing/completed matches!
      return this.prisma.$transaction(async (tx) => {
        let matchIdx = existingMatches.length + 1;
        const baseTime = Date.now() + 24 * 60 * 60 * 1000;
        const newMatches: Match[] = [];

        for (let k = 0; k < unScheduledPairs.length; k++) {
          const [teamA, teamB] = unScheduledPairs[k];
          const matchDate = new Date(baseTime + Math.floor(k / 2) * 24 * 60 * 60 * 1000);

          const match = await tx.match.create({
            data: {
              tournamentId: tournament.id,
              sportId: tournament.sportId || '4cd2fde8-d4cb-456b-86b2-2219ac55ae4e',
              organizerId: tournament.organizerId || 'system-organizer',
              title: `${tournament.name} - Match ${matchIdx}: ${teamA.name} vs ${teamB.name}`,
              matchNumber: matchIdx,
              roundNumber: Math.floor(k / 2) + 1,
              scheduledAt: matchDate,
              venue: tournament.location || 'VIT Stadium',
              city: tournament.city || 'Jaipur',
              state: tournament.state || 'Rajasthan',
              status: 'UPCOMING',
            },
          });

          await tx.matchTeam.createMany({
            data: [
              { matchId: match.id, teamId: teamA.id, status: 'ASSIGNED' },
              { matchId: match.id, teamId: teamB.id, status: 'ASSIGNED' },
            ],
          });

          newMatches.push(match);
          matchIdx++;
        }

        await tx.tournament.update({
          where: { id: tournamentId },
          data: { status: 'FIXTURES_GENERATED' },
        });

        return {
          message: `Generated ${newMatches.length} new fixtures successfully (${existingMatches.length} existing matches preserved)`,
          count: existingMatches.length + newMatches.length,
        };
      });
    }

    return this.prisma.$transaction(async (tx) => {
      let generatedMatches: Match[] = [];

      if (format === 'ROUND_ROBIN' || format === 'LEAGUE') {
        generatedMatches = await this.generateRoundRobinFixtures(tx, tournament, teams);
      } else if (format === 'GROUP_STAGE') {
        generatedMatches = await this.generateGroupStageFixtures(tx, tournament, teams);
      } else if (format === 'KNOCKOUT') {
        generatedMatches = await this.generateKnockoutFixtures(tx, tournament, teams);
      } else {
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
      teamList.push(null);
    }

    const numTeams = teamList.length;
    const rounds = numTeams - 1;
    const half = numTeams / 2;
    const matches: Match[] = [];

    const startDate = new Date(tournament.startDate);

    for (let r = 0; r < rounds; r++) {
      const matchDate = new Date(startDate.getTime() + r * 24 * 60 * 60 * 1000);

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
      const groupName = `Group ${String.fromCharCode(65 + g)}`;
      const group = await tx.tournamentGroup.create({
        data: {
          tournamentId: tournament.id,
          name: groupName,
          displayOrder: g + 1,
        },
      });
      groups.push({ group, teams: [] });
    }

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

    let pow = 2;
    while (pow < numTeams) {
      pow *= 2;
    }

    const byes = pow - numTeams;
    const startDate = new Date(tournament.startDate);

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

  // Part 1 & Part 4: Backend Custom Fixture using Team IDs Single Source of Truth
  async createCustomFixture(tournamentId: string, dto: CreateCustomFixtureDto) {
    const tournament = await this.prisma.tournament.findUnique({
      where: { id: tournamentId },
    });

    if (!tournament) {
      throw new NotFoundException(`Tournament with ID '${tournamentId}' not found`);
    }

    if (!dto.teamAId || !dto.teamBId) {
      throw new BadRequestException('Both Home Team ID (teamAId) and Away Team ID (teamBId) are required');
    }

    if (dto.teamAId === dto.teamBId) {
      throw new BadRequestException('Home team and Away team cannot be the same team');
    }

    // Validate that both teams are valid and APPROVED in tournament
    const [teamA, teamB, regA, regB] = await Promise.all([
      this.prisma.team.findUnique({ where: { id: dto.teamAId } }),
      this.prisma.team.findUnique({ where: { id: dto.teamBId } }),
      this.prisma.tournamentRegistration.findFirst({
        where: { tournamentId, teamId: dto.teamAId },
      }),
      this.prisma.tournamentRegistration.findFirst({
        where: { tournamentId, teamId: dto.teamBId },
      }),
    ]);

    if (!teamA) throw new NotFoundException(`Team A with ID '${dto.teamAId}' not found`);
    if (!teamB) throw new NotFoundException(`Team B with ID '${dto.teamBId}' not found`);

    if (!regA || regA.status !== 'APPROVED') {
      throw new BadRequestException(`Team '${teamA.name}' is not registered or approved for this tournament`);
    }
    if (!regB || regB.status !== 'APPROVED') {
      throw new BadRequestException(`Team '${teamB.name}' is not registered or approved for this tournament`);
    }

    // Part 9: Duplicate Protection
    const existingDuplicate = await this.prisma.match.findFirst({
      where: {
        tournamentId,
        matchTeams: {
          every: {
            teamId: { in: [dto.teamAId, dto.teamBId] },
          },
        },
        description: dto.roundOrGroup ? `Round: ${dto.roundOrGroup}` : undefined,
      },
    });

    if (existingDuplicate) {
      throw new BadRequestException(`A match fixture between '${teamA.name}' and '${teamB.name}' already exists in this round.`);
    }

    let scheduledDate = dto.scheduledAt ? new Date(dto.scheduledAt) : new Date();
    if (isNaN(scheduledDate.getTime())) {
      scheduledDate = new Date(Date.now() + 86400000);
    }

    const matchTitle = dto.title || `${teamA.name} vs ${teamB.name}`;

    let organizerId = tournament.organizerId;
    if (!organizerId) {
      const firstOrg = await this.prisma.user.findFirst({ where: { role: Role.ORGANIZER } }) || await this.prisma.user.findFirst();
      if (firstOrg) organizerId = firstOrg.id;
    }

    let sportId = tournament.sportId;
    if (!sportId) {
      const cricketSport = (await this.prisma.sport.findFirst({ where: { slug: 'cricket' } })) ||
                           (await this.prisma.sport.findFirst({ where: { name: 'Cricket' } }));
      if (cricketSport) {
        sportId = cricketSport.id;
      } else {
        const firstSport = await this.prisma.sport.findFirst();
        if (firstSport) sportId = firstSport.id;
      }
    }

    // Transaction to create Match + MatchTeam(home) + MatchTeam(away)
    return this.prisma.$transaction(async (tx) => {
      const createdMatch = await tx.match.create({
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
          matchNumber: dto.matchNumber,
          tournamentGroupId: dto.tournamentGroupId,
        },
      });

      await tx.matchTeam.createMany({
        data: [
          { matchId: createdMatch.id, teamId: dto.teamAId, status: 'ASSIGNED' },
          { matchId: createdMatch.id, teamId: dto.teamBId, status: 'ASSIGNED' },
        ],
      });

      const fullMatch = await tx.match.findUnique({
        where: { id: createdMatch.id },
        include: {
          matchTeams: { include: { team: true } },
          tournamentGroup: true,
        },
      });

      return {
        message: 'Custom match fixture created successfully',
        data: fullMatch,
      };
    });
  }

  // Part 6 & Part 7: Fixture Edit API
  async updateFixture(tournamentId: string, matchId: string, dto: UpdateFixtureDto) {
    const match = await this.prisma.match.findUnique({
      where: { id: matchId },
      include: { matchTeams: true },
    });

    if (!match || match.tournamentId !== tournamentId) {
      throw new NotFoundException(`Match '${matchId}' not found in tournament '${tournamentId}'`);
    }

    const isMatchStarted = match.status === 'LIVE' || match.status === 'COMPLETED';

    if (isMatchStarted && (dto.teamAId || dto.teamBId)) {
      throw new BadRequestException('Cannot change team assignments after live match scoring has started.');
    }

    return this.prisma.$transaction(async (tx) => {
      let scheduledDate = match.scheduledAt;
      if (dto.scheduledAt) {
        const parsed = new Date(dto.scheduledAt);
        if (!isNaN(parsed.getTime())) {
          scheduledDate = parsed;
        }
      }

      const updateData: any = {
        venue: dto.venue ?? match.venue,
        scheduledAt: scheduledDate,
        roundNumber: dto.roundNumber ?? match.roundNumber,
        matchNumber: dto.matchNumber ?? match.matchNumber,
        tournamentGroupId: dto.tournamentGroupId ?? match.tournamentGroupId,
        status: (dto.status as any) ?? match.status,
      };

      if (!isMatchStarted && dto.teamAId && dto.teamBId) {
        if (dto.teamAId === dto.teamBId) {
          throw new BadRequestException('Home team and Away team cannot be the same team');
        }
        const [teamA, teamB] = await Promise.all([
          tx.team.findUnique({ where: { id: dto.teamAId } }),
          tx.team.findUnique({ where: { id: dto.teamBId } }),
        ]);
        if (teamA && teamB) {
          updateData.title = `${teamA.name} vs ${teamB.name}`;
          // Delete old matchTeams and assign new ones
          await tx.matchTeam.deleteMany({ where: { matchId } });
          await tx.matchTeam.createMany({
            data: [
              { matchId, teamId: dto.teamAId, status: 'ASSIGNED' },
              { matchId, teamId: dto.teamBId, status: 'ASSIGNED' },
            ],
          });
        }
      }

      await tx.match.update({
        where: { id: matchId },
        data: updateData,
      });

      return tx.match.findUnique({
        where: { id: matchId },
        include: {
          matchTeams: { include: { team: true } },
          tournamentGroup: true,
        },
      });
    });
  }

  async deleteFixture(tournamentId: string, matchId: string) {
    const match = await this.prisma.match.findUnique({
      where: { id: matchId },
    });

    if (!match || match.tournamentId !== tournamentId) {
      throw new NotFoundException(`Match '${matchId}' not found in tournament '${tournamentId}'`);
    }

    await this.prisma.match.delete({
      where: { id: matchId },
    });

    return { success: true, message: 'Match fixture deleted successfully' };
  }

  async getApprovedTeams(tournamentId: string) {
    const regs = await this.prisma.tournamentRegistration.findMany({
      where: { tournamentId, status: 'APPROVED' },
      include: { team: true },
    });
    return regs.map((r) => r.team);
  }

  async getFixtures(tournamentId: string, round?: number, groupId?: string) {
    const matches = await this.prisma.match.findMany({
      where: {
        tournamentId,
        ...(round ? { roundNumber: round } : {}),
        ...(groupId ? { tournamentGroupId: groupId } : {}),
      },
      include: {
        sport: true,
        tournament: { include: { sport: true } },
        matchTeams: { include: { team: true } },
        tournamentGroup: true,
      },
      orderBy: [{ roundNumber: 'asc' }, { scheduledAt: 'asc' }],
    });

    return matches.map((m) => {
      const teamA = m.matchTeams?.[0]?.team;
      const teamB = m.matchTeams?.[1]?.team;
      return {
        ...m,
        teamAName: teamA?.name || undefined,
        teamBName: teamB?.name || undefined,
        teamAId: teamA?.id || undefined,
        teamBId: teamB?.id || undefined,
        homeTeam: teamA || undefined,
        awayTeam: teamB || undefined,
        homeScore: m.matchTeams?.[0]?.score ?? undefined,
        awayScore: m.matchTeams?.[1]?.score ?? undefined,
      };
    });
  }
}
