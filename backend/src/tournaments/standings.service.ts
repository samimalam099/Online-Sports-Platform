import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

export interface StandingRow {
  teamId: string;
  teamName: string;
  logo?: string;
  played: number;
  won: number;
  drawn: number;
  lost: number;
  points: number;
  scoreFor: number;
  scoreAgainst: number;
  difference: number;
  rank: number;
}

@Injectable()
export class StandingsService {
  constructor(private readonly prisma: PrismaService) {}

  async getStandings(tournamentId: string, groupId?: string): Promise<StandingRow[]> {
    const tournament = await this.prisma.tournament.findUnique({
      where: { id: tournamentId },
    });

    if (!tournament) {
      throw new NotFoundException(`Tournament with ID '${tournamentId}' not found`);
    }

    // Fetch approved teams for this tournament/group
    let teams: any[] = [];
    if (groupId) {
      const groupTeams = await this.prisma.tournamentGroupTeam.findMany({
        where: { groupId },
        include: { team: true },
      });
      teams = groupTeams.map((gt) => gt.team);
    } else {
      const approvedRegs = await this.prisma.tournamentRegistration.findMany({
        where: { tournamentId, status: 'APPROVED' },
        include: { team: true },
      });
      teams = approvedRegs.map((r) => r.team);
    }

    // Map to accumulate standings
    const standingsMap = new Map<string, StandingRow>();

    teams.forEach((t) => {
      standingsMap.set(t.id, {
        teamId: t.id,
        teamName: t.name,
        logo: t.logo || undefined,
        played: 0,
        won: 0,
        drawn: 0,
        lost: 0,
        points: 0,
        scoreFor: 0,
        scoreAgainst: 0,
        difference: 0,
        rank: 1,
      });
    });

    // Fetch completed matches
    const matches = await this.prisma.match.findMany({
      where: {
        tournamentId,
        status: 'COMPLETED',
        ...(groupId ? { tournamentGroupId: groupId } : {}),
      },
      include: {
        matchTeams: { include: { team: true } },
      },
    });

    matches.forEach((m) => {
      if (m.matchTeams.length === 2) {
        const team1 = m.matchTeams[0];
        const team2 = m.matchTeams[1];

        const s1 = parseInt(team1.score || '0', 10) || 0;
        const s2 = parseInt(team2.score || '0', 10) || 0;

        const row1 = standingsMap.get(team1.teamId);
        const row2 = standingsMap.get(team2.teamId);

        if (row1 && row2) {
          row1.played += 1;
          row2.played += 1;

          row1.scoreFor += s1;
          row1.scoreAgainst += s2;

          row2.scoreFor += s2;
          row2.scoreAgainst += s1;

          if (s1 > s2) {
            row1.won += 1;
            row1.points += 3;
            row2.lost += 1;
          } else if (s2 > s1) {
            row2.won += 1;
            row2.points += 3;
            row1.lost += 1;
          } else {
            row1.drawn += 1;
            row1.points += 1;
            row2.drawn += 1;
            row2.points += 1;
          }

          row1.difference = row1.scoreFor - row1.scoreAgainst;
          row2.difference = row2.scoreFor - row2.scoreAgainst;
        }
      }
    });

    // Sort standings
    const sorted = Array.from(standingsMap.values()).sort((a, b) => {
      if (b.points !== a.points) return b.points - a.points;
      if (b.difference !== a.difference) return b.difference - a.difference;
      return b.scoreFor - a.scoreFor;
    });

    // Assign rank
    sorted.forEach((row, idx) => {
      row.rank = idx + 1;
    });

    return sorted;
  }
}
