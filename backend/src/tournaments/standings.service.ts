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
  nrr?: number;
  rank: number;
  adjustmentPoints?: number;
  adjustmentReason?: string;
}

export interface CreateStandingAdjustmentDto {
  teamId: string;
  pointsAdjustment?: number;
  playedAdjustment?: number;
  wonAdjustment?: number;
  drawnAdjustment?: number;
  lostAdjustment?: number;
  scoreForAdjustment?: number;
  scoreAgainstAdjustment?: number;
  reason?: string;
  createdBy?: string;
}

@Injectable()
export class StandingsService {
  constructor(private readonly prisma: PrismaService) {}

  async getStandings(tournamentId: string, groupId?: string): Promise<StandingRow[]> {
    const tournament = await this.prisma.tournament.findUnique({
      where: { id: tournamentId },
      include: { sport: true },
    });

    if (!tournament) {
      throw new NotFoundException(`Tournament with ID '${tournamentId}' not found`);
    }

    const sportSlug = (tournament.sport?.slug || tournament.sport?.name || 'cricket').toLowerCase();
    const isCricket = sportSlug.includes('cricket');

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
        nrr: 0,
        rank: 1,
        adjustmentPoints: 0,
      });
    });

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

          if (team1.result === 'WIN' || team2.result === 'LOSS') {
            row1.won += 1;
            row1.points += isCricket ? 2 : 3;
            row2.lost += 1;
          } else if (team2.result === 'WIN' || team1.result === 'LOSS') {
            row2.won += 1;
            row2.points += isCricket ? 2 : 3;
            row1.lost += 1;
          } else if (team1.result === 'DRAW' || team2.result === 'DRAW') {
            row1.drawn += 1;
            row1.points += 1;
            row2.drawn += 1;
            row2.points += 1;
          } else if (s1 > s2) {
            row1.won += 1;
            row1.points += isCricket ? 2 : 3;
            row2.lost += 1;
          } else if (s2 > s1) {
            row2.won += 1;
            row2.points += isCricket ? 2 : 3;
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

    // Part 11: Apply Manual Adjustments from StandingAdjustment table
    const adjustments = await this.prisma.standingAdjustment.findMany({
      where: { tournamentId },
      include: { team: true },
    });

    adjustments.forEach((adj) => {
      const row = standingsMap.get(adj.teamId);
      if (row) {
        row.played += adj.playedAdjustment || 0;
        row.won += adj.wonAdjustment || 0;
        row.drawn += adj.drawnAdjustment || 0;
        row.lost += adj.lostAdjustment || 0;
        row.points += adj.pointsAdjustment || 0;
        row.scoreFor += adj.scoreForAdjustment || 0;
        row.scoreAgainst += adj.scoreAgainstAdjustment || 0;
        row.difference = row.scoreFor - row.scoreAgainst;
        row.adjustmentPoints = (row.adjustmentPoints || 0) + (adj.pointsAdjustment || 0);
        if (adj.reason) {
          row.adjustmentReason = adj.reason;
        }
      }
    });

    const sorted = Array.from(standingsMap.values()).sort((a, b) => {
      if (b.points !== a.points) return b.points - a.points;
      if (b.difference !== a.difference) return b.difference - a.difference;
      return b.scoreFor - a.scoreFor;
    });

    sorted.forEach((row, idx) => {
      row.rank = idx + 1;
    });

    return sorted;
  }

  async createStandingAdjustment(tournamentId: string, dto: CreateStandingAdjustmentDto) {
    const tournament = await this.prisma.tournament.findUnique({ where: { id: tournamentId } });
    if (!tournament) throw new NotFoundException(`Tournament '${tournamentId}' not found`);

    const team = await this.prisma.team.findUnique({ where: { id: dto.teamId } });
    if (!team) throw new NotFoundException(`Team '${dto.teamId}' not found`);

    return this.prisma.standingAdjustment.create({
      data: {
        tournamentId,
        teamId: dto.teamId,
        pointsAdjustment: Math.round(Number(dto.pointsAdjustment ?? 0)),
        playedAdjustment: Math.round(Number(dto.playedAdjustment ?? 0)),
        wonAdjustment: Math.round(Number(dto.wonAdjustment ?? 0)),
        drawnAdjustment: Math.round(Number(dto.drawnAdjustment ?? 0)),
        lostAdjustment: Math.round(Number(dto.lostAdjustment ?? 0)),
        scoreForAdjustment: Number(dto.scoreForAdjustment ?? 0),
        scoreAgainstAdjustment: Number(dto.scoreAgainstAdjustment ?? 0),
        reason: dto.reason || 'Manual organizer/admin correction',
        createdBy: dto.createdBy || 'ORGANIZER',
      },
    });
  }

  async getStandingAdjustments(tournamentId: string) {
    return this.prisma.standingAdjustment.findMany({
      where: { tournamentId },
      include: { team: true },
      orderBy: { createdAt: 'desc' },
    });
  }

  async deleteStandingAdjustment(adjustmentId: string) {
    return this.prisma.standingAdjustment.delete({
      where: { id: adjustmentId },
    });
  }
}
