import { BadRequestException, ForbiddenException, NotFoundException } from '@nestjs/common';
import { Role } from '@prisma/client';
import * as ExcelJS from 'exceljs';
import * as fs from 'fs';
import {
  ExcelBuilderService,
  sanitizeDownloadFilename,
  sanitizeExcelCell,
} from './excel-builder.service';
import { ExportsService } from './exports.service';
import {
  ALL_SPORT_EXPORT_PROFILES,
  resolveSportExportProfile,
} from './sport-export-profiles';

const ALL_32_SEEDED_SLUGS = [
  'cricket',
  'football',
  'badminton',
  'tennis',
  'basketball',
  'volleyball',
  'table-tennis',
  'kabaddi',
  'kho-kho',
  'hockey',
  'pickleball',
  'squash',
  'swimming',
  'athletics',
  'boxing',
  'mma',
  'wrestling',
  'handball',
  'rugby',
  'padel',
  'chess',
  'cycling',
  'skating',
  'archery',
  'shooting',
  'snooker',
  'golf',
  'gymnastics',
  'esports',
  'fitness',
  'yoga',
  'multi-sport',
];

const FORBIDDEN_ORGANIZER_HEADERS = /payment|amount|transaction|entry fee|revenue|attendance/i;

describe('ExportsModule', () => {
  describe('sanitization helpers', () => {
    it('neutralizes Excel formula injection prefixes while keeping native types', () => {
      expect(sanitizeExcelCell("=cmd|' /C calc'!A0")).toBe("'=cmd|' /C calc'!A0");
      expect(sanitizeExcelCell('+SUM(A1:A2)')).toBe("'+SUM(A1:A2)");
      expect(sanitizeExcelCell('-1+2')).toBe("'-1+2");
      expect(sanitizeExcelCell('@SUM(1,1)')).toBe("'@SUM(1,1)");
      expect(sanitizeExcelCell('\t=1+1')).toBe("'\t=1+1");
      expect(sanitizeExcelCell('\r=1+1')).toBe("'\r=1+1");
      expect(sanitizeExcelCell('Normal Team')).toBe('Normal Team');
      expect(sanitizeExcelCell(42.5)).toBe(42.5);
      expect(sanitizeExcelCell(-10)).toBe(-10);
      expect(sanitizeExcelCell(true)).toBe(true);
      expect(sanitizeExcelCell(Number.NaN)).toBeNull();
      const dt = new Date('2026-01-01T00:00:00.000Z');
      expect(sanitizeExcelCell(dt)).toBe(dt);
    });

    it('sanitizes download filenames against traversal and special chars', () => {
      expect(sanitizeDownloadFilename('../../evil name?.xlsx')).toBe('evil_name.xlsx');
      expect(sanitizeDownloadFilename('   ')).toBe('playxera_export.xlsx');
      expect(sanitizeDownloadFilename('a'.repeat(120))).toHaveLength(85);
    });
  });

  describe('sport-specific export profiles', () => {
    it('explicitly supports all 32 seeded sports (including hyphenated names) and aliases', () => {
      expect(ALL_SPORT_EXPORT_PROFILES).toHaveLength(32);
      for (const slug of ALL_32_SEEDED_SLUGS) {
        const profile = resolveSportExportProfile(slug);
        expect(profile.key).toBe(slug);
        expect(profile.liveScoringColumns.length).toBeGreaterThan(5);
        expect(profile.matchResultColumns.length).toBeGreaterThan(10);
      }
      expect(resolveSportExportProfile('soccer').key).toBe('football');
      expect(resolveSportExportProfile('Box Cricket').key).toBe('cricket');
      expect(resolveSportExportProfile('Kho-Kho').key).toBe('kho-kho');
      expect(resolveSportExportProfile('Multi-Sport').key).toBe('multi-sport');
      expect(resolveSportExportProfile('ping pong').key).toBe('table-tennis');
    });

    it('rejects unknown sports instead of falling back to generic scoring or Cricket', () => {
      expect(() => resolveSportExportProfile('underwater-basket-weaving')).toThrow(
        BadRequestException,
      );
    });

    it('uses genuinely distinct sport-specific Live Scoring columns', () => {
      const cols = (sport: string) =>
        resolveSportExportProfile(sport).liveScoringColumns.map((c) => c.header);

      expect(cols('cricket')).toContain('Over.Ball');
      expect(cols('cricket')).toContain('Striker');
      expect(cols('cricket')).toContain('Bowler');
      expect(cols('football')).toContain('Goal Delta');
      expect(cols('football')).toContain('Card');
      expect(cols('basketball')).toContain('Shot Category');
      expect(cols('kabaddi')).toContain('Raid / Tackle Category');
      expect(cols('hockey')).not.toContain('Over.Ball');
      expect(cols('volleyball')).toContain('Set #');
      expect(cols('swimming')).toContain('Heat / Lap');
      expect(cols('chess')).toContain('Game / Round');
    });
  });

  describe('ExcelBuilderService', () => {
    it('creates a valid temp .xlsx workbook and deletes it cleanly on cleanup', async () => {
      const builder = new ExcelBuilderService();
      const generated = await builder.buildTempWorkbook(
        [
          {
            name: 'Report: A/B*?[1]',
            title: 'Test Report',
            columns: [
              { header: 'Name', key: 'name', width: 20 },
              { header: 'Amount', key: 'amount', width: 14, numFmt: '#,##0.00' },
            ],
            rows: [
              { name: '=HYPERLINK("http://evil")', amount: 1500.5 },
              { name: 'Jaipur Kings', amount: 2000 },
            ],
          },
        ],
        'test_report',
      );

      expect(fs.existsSync(generated.filePath)).toBe(true);

      const wb = new ExcelJS.Workbook();
      await wb.xlsx.readFile(generated.filePath);
      expect(wb.worksheets).toHaveLength(1);
      const ws = wb.worksheets[0];
      expect(ws.name).toBe('Report  A B   1');
      expect(ws.getCell(4, 1).value).toBe("'=HYPERLINK(\"http://evil\")");
      expect(ws.getCell(4, 2).value).toBe(1500.5);

      await generated.cleanup();
      expect(fs.existsSync(generated.filePath)).toBe(false);
      await expect(generated.cleanup()).resolves.toBeUndefined();
    });
  });

  describe('ExportsService authorization, validation & sport-specific workbooks', () => {
    const makeService = (prismaOverrides: any = {}) => {
      const prisma: any = {
        tournament: { findUnique: jest.fn(), findMany: jest.fn() },
        tournamentRegistration: { findMany: jest.fn() },
        match: { findMany: jest.fn() },
        sport: { findFirst: jest.fn() },
        playerMatchStatistic: { findMany: jest.fn() },
        matchScoringEvent: { findMany: jest.fn() },
        matchActivePlayerState: { findMany: jest.fn() },
        ground: { findUnique: jest.fn(), findMany: jest.fn() },
        booking: { findMany: jest.fn() },
        academy: { findUnique: jest.fn(), findMany: jest.fn() },
        academyMembership: { findMany: jest.fn() },
        academySession: { findMany: jest.fn() },
        academyCoach: { findMany: jest.fn() },
        attendance: { findMany: jest.fn() },
        ...prismaOverrides,
      };
      const builder = new ExcelBuilderService();
      return { service: new ExportsService(prisma, builder), prisma };
    };

    it('blocks non-owner organizer from exporting another organizer tournament', async () => {
      const { service, prisma } = makeService();
      prisma.tournament.findUnique.mockResolvedValue({
        id: 't1',
        organizerId: 'owner-1',
        sportId: 's1',
        sport: { id: 's1', name: 'Cricket', slug: 'cricket' },
      });

      await expect(
        service.exportTournamentReport('t1', 'other-org', Role.ORGANIZER, {}),
      ).rejects.toThrow(ForbiddenException);
    });

    it('throws NotFoundException when tournament does not exist', async () => {
      const { service, prisma } = makeService();
      prisma.tournament.findUnique.mockResolvedValue(null);

      await expect(
        service.exportTournamentReport('missing', 'org-1', Role.ORGANIZER, {}),
      ).rejects.toThrow(NotFoundException);
    });

    it('generates exact 4 Cricket worksheets with real CricketScoringStrategy & NO payment/attendance columns', async () => {
      const { service, prisma } = makeService();
      prisma.tournament.findUnique.mockResolvedValue({
        id: 't-cricket',
        slug: 'jaipur-t20',
        name: 'Jaipur T20 Cup',
        organizerId: 'org-1',
        sportId: 'sp-cric',
        sport: { id: 'sp-cric', name: 'Cricket', slug: 'cricket' },
      });
      prisma.tournamentRegistration.findMany.mockResolvedValue([
        {
          id: 'reg-1',
          status: 'APPROVED',
          registeredAt: new Date('2026-12-01T10:00:00Z'),
          approvedAt: new Date('2026-12-02T10:00:00Z'),
          rejectionReason: null,
          rosterDetails: null,
          tournament: { name: 'Jaipur T20 Cup', sport: { name: 'Cricket' } },
          team: {
            id: 'tm-a',
            name: 'Jaipur Kings',
            city: 'Jaipur',
            organizer: { name: 'Capt A', email: 'a@x.com', mobile: '9999999999' },
            members: [
              {
                status: 'ACTIVE',
                joinedAt: new Date(),
                player: {
                  id: 'p-1',
                  playerCode: 'PLY-1',
                  primaryPosition: 'Batter',
                  user: { name: 'Virat Demo', email: 'v@x.com', mobile: '9888888888' },
                },
              },
            ],
          },
        },
      ]);
      prisma.match.findMany.mockResolvedValue([
        {
          id: 'm-1',
          title: 'Final',
          roundNumber: 1,
          matchNumber: 1,
          status: 'LIVE',
          venue: 'SMS Stadium',
          city: 'Jaipur',
          scheduledAt: new Date('2026-12-10T14:00:00Z'),
          matchTeams: [
            { teamId: 'tm-a', status: 'PLAYING', score: null, result: null, team: { name: 'Jaipur Kings' } },
            { teamId: 'tm-b', status: 'PLAYING', score: null, result: null, team: { name: 'Udaipur Royals' } },
          ],
          matchPlayers: [],
        },
      ]);
      prisma.playerMatchStatistic.findMany.mockResolvedValue([
        {
          playerId: 'p-1',
          runs: 10,
          ballsFaced: 2,
          fours: 1,
          sixes: 1,
          isOut: false,
          wickets: 0,
          oversBowled: '0.0',
          runsConceded: 0,
          maidens: 0,
          catches: 0,
          runOuts: 0,
          stumpings: 0,
          goals: 0,
          assists: 0,
          minutesPlayed: 0,
          cleanSheet: false,
          yellowCards: 0,
          redCards: 0,
          points: 0,
          setsWon: 0,
          setsLost: 0,
          gamesWon: 0,
          gamesLost: 0,
          touchPoints: 0,
          tacklePoints: 0,
          customStats: null,
        },
      ]);
      prisma.matchScoringEvent.findMany.mockResolvedValue([
        {
          id: 'e1',
          matchId: 'm-1',
          gameType: 'CRICKET',
          teamId: 'tm-a',
          playerId: 'p-1',
          secondaryPlayerId: null,
          eventType: 'FOUR',
          eventValue: 4,
          period: 'INNINGS_1',
          sequenceNumber: 1,
          metadata: { strikerId: 'p-1', bowler: 'Bowler X' },
          isReversed: false,
          createdAt: new Date('2026-12-10T14:05:00Z'),
        },
        {
          id: 'e2',
          matchId: 'm-1',
          gameType: 'CRICKET',
          teamId: 'tm-a',
          playerId: 'p-1',
          secondaryPlayerId: null,
          eventType: 'SIX',
          eventValue: 6,
          period: 'INNINGS_1',
          sequenceNumber: 2,
          metadata: { strikerId: 'p-1', bowler: 'Bowler X' },
          isReversed: false,
          createdAt: new Date('2026-12-10T14:06:00Z'),
        },
      ]);
      prisma.matchActivePlayerState.findMany.mockResolvedValue([
        {
          matchId: 'm-1',
          strikerId: 'p-1',
          nonStrikerId: null,
          bowlerId: null,
          innings: 1,
          battingTeamId: 'tm-a',
          bowlingTeamId: 'tm-b',
          maxOvers: 20,
        },
      ]);

      const file = await service.exportTournamentReport('t-cricket', 'org-1', Role.ORGANIZER, {});
      try {
        const wb = new ExcelJS.Workbook();
        await wb.xlsx.readFile(file.filePath);

        expect(wb.worksheets.map((w) => w.name)).toEqual([
          'Team Registration',
          'Player List',
          'Live Scoring',
          'Match Results',
        ]);

        // Assert zero payment/attendance headers anywhere in Organizer workbook
        for (const ws of wb.worksheets) {
          const headerValues = ws.getRow(4).values as any[];
          for (const h of headerValues) {
            if (typeof h === 'string') {
              expect(h).not.toMatch(FORBIDDEN_ORGANIZER_HEADERS);
            }
          }
        }

        // Verify real CricketScoringStrategy output: 10 runs, 0 wkts, 0.2 overs
        const resultsSheet = wb.getWorksheet('Match Results')!;
        const headers = resultsSheet.getRow(4).values as string[];
        const row = resultsSheet.getRow(5).values as any[];
        const runsIdx = headers.indexOf('Team A Runs');
        const oversIdx = headers.indexOf('Team A Overs');
        expect(row[runsIdx]).toBe(10);
        expect(row[oversIdx]).toBe('0.2');

        // Verify Cricket Live Scoring delivery running over
        const liveSheet = wb.getWorksheet('Live Scoring')!;
        const liveHeaders = liveSheet.getRow(4).values as string[];
        const overBallIdx = liveHeaders.indexOf('Over.Ball');
        expect(liveSheet.getRow(5).getCell(overBallIdx).value).toBe('0.1');
        expect(liveSheet.getRow(6).getCell(overBallIdx).value).toBe('0.2');
      } finally {
        await file.cleanup();
      }
    });

    it('generates valid empty 4-sheet sport-specific report and handles missing scoring table (P2021)', async () => {
      const { service, prisma } = makeService();
      prisma.sport.findFirst.mockResolvedValue({ id: 'sp-fb', name: 'Football', slug: 'football' });
      prisma.tournamentRegistration.findMany.mockResolvedValue([]);
      prisma.match.findMany.mockResolvedValue([
        {
          id: 'm-fb',
          title: 'SF',
          roundNumber: 1,
          matchNumber: 1,
          status: 'UPCOMING',
          venue: 'Ground 1',
          city: 'Jaipur',
          scheduledAt: new Date('2026-12-12T16:00:00Z'),
          matchTeams: [],
          matchPlayers: [],
        },
      ]);
      prisma.playerMatchStatistic.findMany.mockResolvedValue([]);
      prisma.matchScoringEvent.findMany.mockRejectedValue({ code: 'P2021' });
      prisma.matchActivePlayerState.findMany.mockRejectedValue({ code: 'P2021' });

      const file = await service.exportOrganizerSportReport('football', 'org-1', Role.ORGANIZER, {});
      try {
        const wb = new ExcelJS.Workbook();
        await wb.xlsx.readFile(file.filePath);
        expect(wb.worksheets.map((w) => w.name)).toEqual([
          'Team Registration',
          'Player List',
          'Live Scoring',
          'Match Results',
        ]);
        const liveWs = wb.getWorksheet('Live Scoring')!;
        expect(String(liveWs.getCell(2, 1).value)).toContain('match_scoring_events is not migrated');
      } finally {
        await file.cleanup();
      }
    });

    it('blocks ground owner from exporting another owner ground bookings', async () => {
      const { service, prisma } = makeService();
      prisma.ground.findUnique.mockResolvedValue({ id: 'g1', ownerId: 'go-1' });

      await expect(
        service.exportGroundOwnerBookings('go-2', Role.GROUND_OWNER, { groundId: 'g1' }),
      ).rejects.toThrow(ForbiddenException);
    });

    it('rejects inverted date range and invalid status enum', async () => {
      const { service } = makeService();

      await expect(
        service.exportGroundOwnerBookings('go-1', Role.GROUND_OWNER, {
          fromDate: '2026-12-31',
          toDate: '2026-01-01',
        }),
      ).rejects.toThrow(BadRequestException);

      await expect(
        service.exportGroundOwnerBookings('go-1', Role.GROUND_OWNER, {
          status: 'NOT_A_REAL_STATUS',
        }),
      ).rejects.toThrow(BadRequestException);
    });

    it('blocks non-owner from exporting another owner academy', async () => {
      const { service, prisma } = makeService();
      prisma.academy.findUnique.mockResolvedValue({
        id: 'a1',
        ownerId: 'ao-1',
        owner: { name: 'AO', email: 'ao@example.com' },
        academySports: [],
      });

      await expect(
        service.exportAcademyReport('a1', 'ao-2', Role.ORGANIZER, {}),
      ).rejects.toThrow(ForbiddenException);
    });

    it('queries MySQL attendances strictly for ACTIVE academy coaches', async () => {
      const { service, prisma } = makeService();
      prisma.academy.findUnique.mockResolvedValue({
        id: 'a1',
        slug: 'royal-academy',
        academyName: 'Royal Academy',
        ownerId: 'ao-1',
        city: 'Jaipur',
        verificationStatus: 'VERIFIED',
        owner: { name: 'AO', email: 'ao@example.com' },
        academySports: [],
      });
      prisma.academyMembership.findMany.mockResolvedValue([]);
      prisma.academySession.findMany.mockResolvedValue([]);
      prisma.academyCoach.findMany.mockResolvedValue([
        { coachId: 'c-active', status: 'ACTIVE', role: 'HEAD_COACH', joinedAt: new Date(), coach: { user: { name: 'Active Coach', email: 'a@x.com', mobile: '9999999999' }, sport: { name: 'Cricket' } } },
        { coachId: 'c-inactive', status: 'INACTIVE', role: 'ASSISTANT', joinedAt: new Date(), coach: { user: { name: 'Old Coach', email: 'b@x.com', mobile: '8888888888' }, sport: { name: 'Cricket' } } },
      ]);
      prisma.attendance.findMany.mockResolvedValue([]);

      const file = await service.exportAcademyReport('a1', 'ao-1', Role.ORGANIZER, {});
      try {
        expect(prisma.attendance.findMany).toHaveBeenCalledWith(
          expect.objectContaining({
            where: {
              session: {
                coachId: { in: ['c-active'] },
              },
            },
          }),
        );
      } finally {
        await file.cleanup();
      }
    });
  });
});
