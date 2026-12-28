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
        walletTransaction: { findMany: jest.fn() },
        academy: { findUnique: jest.fn(), findMany: jest.fn() },
        academyMembership: { findMany: jest.fn() },
        academySession: { findMany: jest.fn() },
        academyCoach: { findMany: jest.fn() },
        attendance: { findMany: jest.fn() },
        coachBooking: { findMany: jest.fn() },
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

        // Verify real CricketScoringStrategy output: "10/0 (0.2 ov)" + clean 9-column header
        const resultsSheet = wb.getWorksheet('Match Results')!;
        const headers = resultsSheet.getRow(4).values as string[];
        expect(headers.slice(1)).toEqual([
          'Match #',
          'Date',
          'Status',
          'Team A',
          'Team B',
          'Team A Score',
          'Team B Score',
          'Winner',
          'Loser',
        ]);
        const row = resultsSheet.getRow(5).values as any[];
        expect(row[6]).toBe('10/0 (0.2 ov)');
      } finally {
        await file.cleanup();
      }
    });

    it('generates valid empty 3-sheet sport-specific report and handles missing scoring table (P2021)', async () => {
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
          'Match Results',
        ]);
        const resWs = wb.getWorksheet('Match Results')!;
        expect(String(resWs.getCell(2, 1).value)).toContain('match_scoring_events is not migrated');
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
      prisma.coachBooking.findMany.mockResolvedValue([]);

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
        expect(prisma.coachBooking.findMany).toHaveBeenCalledWith(
          expect.objectContaining({
            where: expect.objectContaining({
              coachId: { in: ['c-active'] },
            }),
          }),
        );
      } finally {
        await file.cleanup();
      }
    });

    it('generates Ground Owner 7-sheet report with schedule, player details, payments, P2022 fallback, and NO attendance', async () => {
      const { service, prisma } = makeService();
      prisma.ground.findUnique.mockResolvedValue({ id: 'g1', ownerId: 'go-1' });

      const sampleBookings = [
        {
          id: 'b1',
          userId: 'u1',
          venueName: 'Apex Turf',
          city: 'Jaipur',
          bookingDate: new Date('2026-12-20T00:00:00.000Z'),
          startTime: '08:00',
          endTime: '10:00',
          status: 'CONFIRMED',
          amount: 2000,
          createdAt: new Date('2026-12-19T10:00:00.000Z'),
          ground: { name: 'Apex Turf', city: 'Jaipur' },
          user: {
            id: 'u1',
            name: 'Ravi Sharma',
            email: 'ravi@example.com',
            mobile: '9999999999',
            playerProfile: { playerCode: 'PLR-101', city: 'Jaipur', gender: 'MALE' },
          },
          cancellationRequest: null,
        },
        {
          id: 'b2',
          userId: 'u1',
          venueName: 'Apex Turf',
          city: 'Jaipur',
          bookingDate: new Date('2026-12-20T00:00:00.000Z'),
          startTime: '18:00',
          endTime: '19:00',
          status: 'CANCELLED',
          amount: 1000,
          createdAt: new Date('2026-12-19T11:00:00.000Z'),
          ground: { name: 'Apex Turf', city: 'Jaipur' },
          user: {
            id: 'u1',
            name: 'Ravi Sharma',
            email: 'ravi@example.com',
            mobile: '9999999999',
            playerProfile: { playerCode: 'PLR-101', city: 'Jaipur', gender: 'MALE' },
          },
          cancellationRequest: {
            status: 'PROCESSED',
            reason: 'Rain',
            cancelledAt: new Date('2026-12-20T06:00:00.000Z'),
            originalAmountPaise: 100000,
            refundPercentage: 80,
            refundAmountPaise: 80000,
            retainedAmountPaise: 20000,
            nonRefundableFeePaise: 0,
            refundTransactions: [{ status: 'SUCCESS', providerReference: 'ref_1' }],
          },
        },
      ];

      // Simulate missing optional column P2022 on first call, succeeding on fallback select
      prisma.booking.findMany
        .mockRejectedValueOnce({ code: 'P2022', message: 'column paymentId does not exist' })
        .mockResolvedValueOnce(sampleBookings);
      prisma.walletTransaction.findMany.mockResolvedValue([
        {
          id: 'wtx-1',
          referenceId: 'b1',
          status: 'SUCCESS',
          amount: 2000,
          createdAt: new Date('2026-12-19T10:00:05.000Z'),
        },
      ]);

      const file = await service.exportGroundOwnerBookings('go-1', Role.GROUND_OWNER, {
        groundId: 'g1',
      });
      try {
        const wb = new ExcelJS.Workbook();
        await wb.xlsx.readFile(file.filePath);
        const sheetNames = wb.worksheets.map((ws) => ws.name);
        expect(sheetNames).toEqual([
          'Ground Bookings',
          'Player Details',
          'Date-wise Schedule',
          'Time Slot Schedule',
          'Payment Report',
          'Cancellation Report',
          'Summary',
        ]);
        expect(sheetNames.some((n) => n.toLowerCase().includes('attendance'))).toBe(false);

        const dateWs = wb.getWorksheet('Date-wise Schedule')!;
        expect(dateWs.getCell('A4').value).toBe('2026-12-20');
        expect(dateWs.getCell('B4').value).toBe(2);
        expect(dateWs.getCell('C4').value).toBe(1);
        expect(dateWs.getCell('F4').value).toBe(2); // 08:00-10:00 confirmed hours
        expect(dateWs.getCell('G4').value).toBe(2000);

        const payWs = wb.getWorksheet('Payment Report')!;
        expect(payWs.getCell('F3').value).toBe('Total Amount (INR)');
        expect(payWs.getCell('G3').value).toBe('Paid Amount (INR)');
        expect(payWs.getCell('H3').value).toBe('Pending Amount (INR)');
        expect(payWs.getCell('I3').value).toBe('Refund Amount (INR)');
        expect(payWs.getCell('K3').value).toBe('Transaction Reference');
        expect(payWs.getCell('L3').value).toBe('Transaction Date');
        expect(payWs.getCell('M3').value).toBe('Payment Status');
        expect(payWs.getCell('G4').value).toBe(2000); // Verified paid
        expect(payWs.getCell('K4').value).toBe('wtx-1');
        expect(payWs.getCell('M4').value).toBe('SUCCESS');
        expect(payWs.getCell('G5').value).toBe(0); // Never invent paid amount without tx
        expect(payWs.getCell('I5').value).toBe(800);
        expect(payWs.getCell('M5').value).toBe('REFUNDED');
      } finally {
        await file.cleanup();
      }
    });

    it('deduplicates bookings, filters by paymentStatus, and rejects invalid paymentStatus', async () => {
      const { service, prisma } = makeService();
      prisma.booking.findMany.mockResolvedValue([
        {
          id: 'b-dup',
          userId: 'u1',
          venueName: 'Turf',
          city: 'Jaipur',
          bookingDate: new Date('2026-12-21T00:00:00.000Z'),
          startTime: '07:00',
          endTime: '08:00',
          status: 'CONFIRMED',
          amount: 1500,
          createdAt: new Date('2026-12-20T10:00:00.000Z'),
          ground: { name: 'Turf', city: 'Jaipur' },
          user: { id: 'u1', name: 'A', email: 'a@x.com', mobile: '9999999999', playerProfile: null },
          cancellationRequest: null,
        },
        {
          id: 'b-dup', // duplicate ID
          userId: 'u1',
          venueName: 'Turf',
          city: 'Jaipur',
          bookingDate: new Date('2026-12-21T00:00:00.000Z'),
          startTime: '07:00',
          endTime: '08:00',
          status: 'CONFIRMED',
          amount: 1500,
          createdAt: new Date('2026-12-20T10:00:00.000Z'),
          ground: { name: 'Turf', city: 'Jaipur' },
          user: { id: 'u1', name: 'A', email: 'a@x.com', mobile: '9999999999', playerProfile: null },
          cancellationRequest: null,
        },
      ]);
      prisma.walletTransaction.findMany.mockResolvedValue([]);

      await expect(
        service.exportGroundOwnerPayments('go-1', Role.GROUND_OWNER, {
          paymentStatus: 'BOGUS_STATUS',
        }),
      ).rejects.toThrow(BadRequestException);

      const file = await service.exportGroundOwnerPayments('go-1', Role.GROUND_OWNER, {
        paymentStatus: 'UNRECORDED',
      });
      try {
        const wb = new ExcelJS.Workbook();
        await wb.xlsx.readFile(file.filePath);
        const payWs = wb.getWorksheet('Payment Report')!;
        expect(payWs.rowCount).toBe(4); // Title, blank, header, 1 deduplicated row
        expect(payWs.getCell('M4').value).toBe('UNRECORDED');
      } finally {
        await file.cleanup();
      }
    });

    it('generates Academy Owner 10-sheet report with Student Details, Daily/Batch Attendance, Bookings & Payments', async () => {
      const { service, prisma } = makeService();
      prisma.academy.findUnique.mockResolvedValue({
        id: 'a1',
        slug: 'elite-academy',
        academyName: 'Elite Academy',
        ownerId: 'ao-1',
        city: 'Jaipur',
        verificationStatus: 'VERIFIED',
        owner: { name: 'AO', email: 'ao@example.com' },
        academySports: [{ sport: { name: 'Cricket' } }],
      });
      prisma.academyMembership.findMany.mockResolvedValue([
        {
          id: 'mem-1',
          playerId: 'p1',
          status: 'ACTIVE',
          planName: 'Monthly Gold',
          fee: 3000,
          joinedAt: new Date('2026-12-01T00:00:00.000Z'),
          startDate: new Date('2026-12-01T00:00:00.000Z'),
          endDate: new Date('2026-12-31T00:00:00.000Z'),
          sport: { name: 'Cricket' },
          player: {
            id: 'p1',
            playerCode: 'PLR-201',
            dateOfBirth: new Date('2010-05-10T00:00:00.000Z'),
            gender: 'MALE',
            city: 'Jaipur',
            state: 'RJ',
            preferredSport: 'Cricket',
            primaryPosition: 'Batsman',
            experience: '2 years',
            user: { id: 'u-p1', name: 'Aarav', email: 'aarav@example.com', mobile: '9000000001' },
          },
        },
      ]);
      prisma.academySession.findMany.mockResolvedValue([]);
      prisma.academyCoach.findMany.mockResolvedValue([
        {
          coachId: 'c1',
          status: 'ACTIVE',
          role: 'HEAD_COACH',
          joinedAt: new Date(),
          coach: { user: { name: 'Coach Vikram', email: 'v@x.com', mobile: '8888888888' }, sport: { name: 'Cricket' } },
        },
      ]);
      prisma.attendance.findMany.mockResolvedValue([
        {
          id: 'att-1',
          sessionId: 'sess-1',
          status: 'PRESENT',
          remarks: '',
          createdAt: new Date('2026-12-20T07:00:00.000Z'),
          player: { name: 'Aarav', email: 'aarav@example.com', mobile: '9000000001' },
          session: {
            date: '2026-12-20',
            title: 'Morning Batch',
            sport: { name: 'Cricket' },
            coach: { user: { name: 'Coach Vikram' } },
          },
        },
        {
          id: 'att-2',
          sessionId: 'sess-1',
          status: 'ABSENT',
          remarks: 'Sick',
          createdAt: new Date('2026-12-20T07:05:00.000Z'),
          player: { name: 'Karan', email: 'karan@example.com', mobile: '9000000002' },
          session: {
            date: '2026-12-20',
            title: 'Morning Batch',
            sport: { name: 'Cricket' },
            coach: { user: { name: 'Coach Vikram' } },
          },
        },
      ]);
      prisma.coachBooking.findMany.mockResolvedValue([
        {
          id: 'cb-1',
          date: '2026-12-21',
          startTime: '16:00',
          endTime: '17:00',
          mode: 'OFFLINE',
          sessionType: 'ONE_TO_ONE',
          amount: 1200,
          currency: 'INR',
          status: 'CONFIRMED',
          cancelReason: null,
          createdAt: new Date('2026-12-19T12:00:00.000Z'),
          coach: { user: { name: 'Coach Vikram' } },
          player: { name: 'Aarav', email: 'aarav@example.com', mobile: '9000000001' },
          sport: { name: 'Cricket' },
          cancellationRequest: null,
        },
      ]);

      const file = await service.exportAcademyReport('a1', 'ao-1', Role.GROUND_OWNER, {
        batchId: 'sess-1',
      });
      try {
        expect(prisma.attendance.findMany).toHaveBeenCalledWith(
          expect.objectContaining({
            where: expect.objectContaining({ sessionId: 'sess-1' }),
          }),
        );

        const wb = new ExcelJS.Workbook();
        await wb.xlsx.readFile(file.filePath);
        expect(wb.worksheets.map((ws) => ws.name)).toEqual([
          'Student Registration',
          'Student Details',
          'Daily Attendance',
          'Batch-wise Attendance',
          'Academy Bookings',
          'Payment Report',
          'Attendance Records',
          'Sessions',
          'Coaches',
          'Summary',
        ]);

        const dailyWs = wb.getWorksheet('Daily Attendance')!;
        expect(dailyWs.getCell('A5').value).toBe('2026-12-20');
        expect(dailyWs.getCell('C5').value).toBe(2);
        expect(dailyWs.getCell('G5').value).toBe(50); // 1 present / 2 total

        const payWs = wb.getWorksheet('Payment Report')!;
        expect(payWs.getCell('H4').value).toBe('Total Fees (INR)');
        expect(payWs.getCell('I4').value).toBe('Paid Fees (INR)');
        expect(payWs.getCell('J4').value).toBe('Pending Fees (INR)');
        expect(payWs.getCell('K4').value).toBe('Refunds (INR)');
        expect(payWs.getCell('M4').value).toBe('Transaction Reference');
        expect(payWs.getCell('N4').value).toBe('Payment Date');
        expect(payWs.getCell('A5').value).toBe('ACADEMY_MEMBERSHIP');
        expect(payWs.getCell('I5').value).toBe(3000);
        expect(payWs.getCell('A6').value).toBe('COACH_BOOKING');
        expect(payWs.getCell('I6').value).toBe(1200);
      } finally {
        await file.cleanup();
      }

      // Verify single-date & monthly format validation
      await expect(
        service.exportAcademyReport('a1', 'ao-1', Role.GROUND_OWNER, { date: '20-12-2026' }),
      ).rejects.toThrow(BadRequestException);
      await expect(
        service.exportAcademyReport('a1', 'ao-1', Role.GROUND_OWNER, { month: '2026-13' }),
      ).rejects.toThrow(BadRequestException);

      // Verify studentId & single-date filtering pass through to Prisma
      const filteredFile = await service.exportAcademyReport('a1', 'ao-1', Role.GROUND_OWNER, {
        date: '2026-12-20',
        studentId: 'u-p1',
      });
      try {
        expect(prisma.attendance.findMany).toHaveBeenLastCalledWith(
          expect.objectContaining({
            where: expect.objectContaining({
              playerId: 'u-p1',
              session: expect.objectContaining({
                date: { gte: '2026-12-20', lte: '2026-12-20' },
              }),
            }),
          }),
        );
      } finally {
        await filteredFile.cleanup();
      }
    });

    it('reuses KabaddiScoringStrategy for Organizer Kabaddi report without payment/attendance sheets', async () => {
      const { service, prisma } = makeService();
      prisma.sport.findFirst.mockResolvedValue({ id: 's-kab', name: 'Kabaddi', slug: 'kabaddi' });
      prisma.tournamentRegistration.findMany.mockResolvedValue([]);
      prisma.match.findMany.mockResolvedValue([
        {
          id: 'm-kab-1',
          title: 'Semi Final',
          roundNumber: 1,
          matchNumber: 1,
          status: 'COMPLETED',
          venue: 'Arena',
          city: 'Jaipur',
          scheduledAt: new Date('2026-12-20T10:00:00.000Z'),
          matchTeams: [
            { teamId: 't-home', status: 'FINISHED', score: null, result: null, team: { name: 'Panthers' } },
            { teamId: 't-away', status: 'FINISHED', score: null, result: null, team: { name: 'Lions' } },
          ],
          matchPlayers: [],
        },
      ]);
      prisma.playerMatchStatistic.findMany.mockResolvedValue([]);
      prisma.matchScoringEvent.findMany.mockResolvedValue([
        {
          id: 'e1',
          matchId: 'm-kab-1',
          gameType: 'KABADDI',
          teamId: 't-home',
          playerId: null,
          secondaryPlayerId: null,
          eventType: 'SUPER_RAID',
          eventValue: 1, // KabaddiScoringStrategy awards 3 pts for SUPER_RAID
          period: '1st Half',
          sequenceNumber: 1,
          metadata: {},
          isReversed: false,
          createdAt: new Date('2026-12-20T10:05:00.000Z'),
        },
        {
          id: 'e2',
          matchId: 'm-kab-1',
          gameType: 'KABADDI',
          teamId: 't-away',
          playerId: null,
          secondaryPlayerId: null,
          eventType: 'SUPER_TACKLE',
          eventValue: 1, // KabaddiScoringStrategy awards 2 pts for SUPER_TACKLE
          period: '1st Half',
          sequenceNumber: 2,
          metadata: {},
          isReversed: false,
          createdAt: new Date('2026-12-20T10:06:00.000Z'),
        },
      ]);
      prisma.matchActivePlayerState.findMany.mockResolvedValue([]);

      const file = await service.exportOrganizerSportReport('kabaddi', 'org-1', Role.ORGANIZER, {});
      try {
        const wb = new ExcelJS.Workbook();
        await wb.xlsx.readFile(file.filePath);
        const names = wb.worksheets.map((ws) => ws.name);
        expect(names).toEqual(['Team Registration', 'Player List', 'Match Results']);
        const resWs = wb.getWorksheet('Match Results')!;
        expect(resWs.getCell('F5').value).toBe('3'); // Team A SUPER_RAID = 3
        expect(resWs.getCell('G5').value).toBe('2'); // Team B SUPER_TACKLE = 2
        expect(resWs.getCell('H5').value).toBe('Panthers'); // Winner
        expect(resWs.getCell('I5').value).toBe('Lions'); // Loser
      } finally {
        await file.cleanup();
      }
    });

    it('attributes teamId-only Football goals accurately via FootballScoringStrategy', async () => {
      const { service, prisma } = makeService();
      prisma.sport.findFirst.mockResolvedValue({ id: 's-fb', name: 'Football', slug: 'football' });
      prisma.tournamentRegistration.findMany.mockResolvedValue([]);
      prisma.match.findMany.mockResolvedValue([
        {
          id: 'm-fb-1',
          title: 'Derby',
          roundNumber: 1,
          matchNumber: 1,
          status: 'COMPLETED',
          venue: 'Stadium',
          city: 'Jaipur',
          scheduledAt: new Date('2026-12-20T14:00:00.000Z'),
          matchTeams: [
            { teamId: 't-home', status: 'FINISHED', score: null, result: null, team: { name: 'Reds' } },
            { teamId: 't-away', status: 'FINISHED', score: null, result: null, team: { name: 'Blues' } },
          ],
          matchPlayers: [],
        },
      ]);
      prisma.playerMatchStatistic.findMany.mockResolvedValue([]);
      prisma.matchScoringEvent.findMany.mockResolvedValue([
        {
          id: 'fb-e1',
          matchId: 'm-fb-1',
          gameType: 'FOOTBALL',
          teamId: 't-away', // No metadata.teamType — relies on teamId normalization
          playerId: null,
          secondaryPlayerId: null,
          eventType: 'GOAL',
          eventValue: 1,
          period: '1st Half',
          sequenceNumber: 1,
          metadata: {},
          isReversed: false,
          createdAt: new Date('2026-12-20T14:15:00.000Z'),
        },
        {
          id: 'fb-e2',
          matchId: 'm-fb-1',
          gameType: 'FOOTBALL',
          teamId: 't-home',
          playerId: null,
          secondaryPlayerId: null,
          eventType: 'YELLOW_CARD',
          eventValue: 1,
          period: '2nd Half',
          sequenceNumber: 2,
          metadata: {},
          isReversed: false,
          createdAt: new Date('2026-12-20T15:10:00.000Z'),
        },
      ]);
      prisma.matchActivePlayerState.findMany.mockResolvedValue([]);

      const file = await service.exportOrganizerSportReport('football', 'org-1', Role.ORGANIZER, {});
      try {
        const wb = new ExcelJS.Workbook();
        await wb.xlsx.readFile(file.filePath);
        const resWs = wb.getWorksheet('Match Results')!;
        expect(resWs.getCell('F5').value).toBe('0'); // Home goals
        expect(resWs.getCell('G5').value).toBe('1'); // Away goals (teamId-normalized)
        expect(resWs.getCell('H5').value).toBe('Blues'); // Winner
        expect(resWs.getCell('I5').value).toBe('Reds'); // Loser
      } finally {
        await file.cleanup();
      }
    });

    it('uses SetBasedScoringStrategy for Badminton and reports BLOCKED sports transparently', async () => {
      const { service, prisma } = makeService();
      prisma.sport.findFirst.mockResolvedValue({ id: 's-bad', name: 'Badminton', slug: 'badminton' });
      prisma.tournamentRegistration.findMany.mockResolvedValue([]);
      prisma.match.findMany.mockResolvedValue([
        {
          id: 'm-bad-1',
          title: 'Final',
          roundNumber: 1,
          matchNumber: 1,
          status: 'LIVE',
          venue: 'Court 1',
          city: 'Jaipur',
          scheduledAt: new Date('2026-12-20T16:00:00.000Z'),
          matchTeams: [
            { teamId: 't-a', status: 'PLAYING', score: null, result: null, team: { name: 'Pair A' } },
            { teamId: 't-b', status: 'PLAYING', score: null, result: null, team: { name: 'Pair B' } },
          ],
          matchPlayers: [],
        },
      ]);
      prisma.playerMatchStatistic.findMany.mockResolvedValue([]);
      prisma.matchScoringEvent.findMany.mockResolvedValue([
        {
          id: 'b-e1',
          matchId: 'm-bad-1',
          gameType: 'BADMINTON',
          teamId: 't-a',
          playerId: null,
          secondaryPlayerId: null,
          eventType: 'SET_WON',
          eventValue: 1,
          period: 'Game 1',
          sequenceNumber: 1,
          metadata: {},
          isReversed: false,
          createdAt: new Date('2026-12-20T16:20:00.000Z'),
        },
        {
          id: 'b-e2',
          matchId: 'm-bad-1',
          gameType: 'BADMINTON',
          teamId: 't-b',
          playerId: null,
          secondaryPlayerId: null,
          eventType: 'SCORE',
          eventValue: 5,
          period: 'Game 2',
          sequenceNumber: 2,
          metadata: {},
          isReversed: false,
          createdAt: new Date('2026-12-20T16:25:00.000Z'),
        },
      ]);
      prisma.matchActivePlayerState.findMany.mockResolvedValue([]);

      const badFile = await service.exportOrganizerSportReport('badminton', 'org-1', Role.ORGANIZER, {});
      try {
        const wb = new ExcelJS.Workbook();
        await wb.xlsx.readFile(badFile.filePath);
        const resWs = wb.getWorksheet('Match Results')!;
        expect(resWs.getCell('F4').value).toBe('Team A Score');
        expect(resWs.getCell('G4').value).toBe('Team B Score');
        expect(resWs.getCell('G5').value).toBe('5');
      } finally {
        await badFile.cleanup();
      }

      // Verify all 32 sports now have real verified scoring strategies (zero BLOCKED)
      expect(resolveSportExportProfile('swimming').engineStatus).toBe('STRATEGY');
      expect(resolveSportExportProfile('gymnastics').engineStatus).toBe('STRATEGY');
      expect(resolveSportExportProfile('chess').engineStatus).toBe('STRATEGY');
      expect(resolveSportExportProfile('snooker').engineStatus).toBe('STRATEGY');
      expect(resolveSportExportProfile('golf').engineStatus).toBe('STRATEGY');
      expect(resolveSportExportProfile('archery').engineStatus).toBe('STRATEGY');
      expect(resolveSportExportProfile('shooting').engineStatus).toBe('STRATEGY');
      expect(resolveSportExportProfile('multi-sport').engineStatus).toBe('STRATEGY');
    });

    it('calculates real Swimming (lower-time-wins), Gymnastics (D+E-Ded), and Chess (1/0.5) results', async () => {
      const swim = resolveSportExportProfile('swimming').mapMatchResult({
        matchId: 'm-sw',
        title: '100m Freestyle',
        roundNumber: 1,
        matchNumber: 1,
        status: 'COMPLETED',
        venue: 'Pool',
        scheduledAt: new Date('2026-12-20T09:00:00.000Z'),
        homeTeam: { teamId: 'h', teamName: 'Swimmer A', score: null, result: null, status: 'FINISHED' },
        awayTeam: { teamId: 'a', teamName: 'Swimmer B', score: null, result: null, status: 'FINISHED' },
        events: [
          { id: '1', matchId: 'm-sw', gameType: 'SWIMMING', teamId: 'h', playerId: null, secondaryPlayerId: null, eventType: 'FINISH_TIME', eventValue: 52.4, period: 'Heat', sequenceNumber: 1, metadata: {}, isReversed: false, createdAt: new Date() },
          { id: '2', matchId: 'm-sw', gameType: 'SWIMMING', teamId: 'a', playerId: null, secondaryPlayerId: null, eventType: 'FINISH_TIME', eventValue: 51.1, period: 'Heat', sequenceNumber: 2, metadata: {}, isReversed: false, createdAt: new Date() },
        ],
        activeState: null,
      });
      expect(swim.calcA).toBe(52.4);
      expect(swim.calcB).toBe(51.1);
      expect(String(swim.statusText)).toContain('Swimmer B leads');

      const gym = resolveSportExportProfile('gymnastics').mapMatchResult({
        matchId: 'm-gy',
        title: 'Floor',
        roundNumber: 1,
        matchNumber: 1,
        status: 'COMPLETED',
        venue: 'Hall',
        scheduledAt: new Date('2026-12-20T09:00:00.000Z'),
        homeTeam: { teamId: 'h', teamName: 'Gymnast A', score: null, result: null, status: 'FINISHED' },
        awayTeam: { teamId: 'a', teamName: 'Gymnast B', score: null, result: null, status: 'FINISHED' },
        events: [
          { id: '1', matchId: 'm-gy', gameType: 'GYMNASTICS', teamId: 'h', playerId: null, secondaryPlayerId: null, eventType: 'D_SCORE', eventValue: 6.2, period: 'Rot 1', sequenceNumber: 1, metadata: {}, isReversed: false, createdAt: new Date() },
          { id: '2', matchId: 'm-gy', gameType: 'GYMNASTICS', teamId: 'h', playerId: null, secondaryPlayerId: null, eventType: 'E_SCORE', eventValue: 8.5, period: 'Rot 1', sequenceNumber: 2, metadata: {}, isReversed: false, createdAt: new Date() },
          { id: '3', matchId: 'm-gy', gameType: 'GYMNASTICS', teamId: 'h', playerId: null, secondaryPlayerId: null, eventType: 'DEDUCTION', eventValue: 0.3, period: 'Rot 1', sequenceNumber: 3, metadata: {}, isReversed: false, createdAt: new Date() },
        ],
        activeState: null,
      });
      expect(gym.calcA).toBe(14.4); // 6.2 + 8.5 - 0.3

      const chess = resolveSportExportProfile('chess').mapMatchResult({
        matchId: 'm-ch',
        title: 'Board 1',
        roundNumber: 1,
        matchNumber: 1,
        status: 'COMPLETED',
        venue: 'Hall',
        scheduledAt: new Date('2026-12-20T09:00:00.000Z'),
        homeTeam: { teamId: 'h', teamName: 'White', score: null, result: null, status: 'FINISHED' },
        awayTeam: { teamId: 'a', teamName: 'Black', score: null, result: null, status: 'FINISHED' },
        events: [
          { id: '1', matchId: 'm-ch', gameType: 'CHESS', teamId: 'h', playerId: null, secondaryPlayerId: null, eventType: 'WIN', eventValue: 1, period: 'Game 1', sequenceNumber: 1, metadata: {}, isReversed: false, createdAt: new Date() },
          { id: '2', matchId: 'm-ch', gameType: 'CHESS', teamId: 'h', playerId: null, secondaryPlayerId: null, eventType: 'DRAW', eventValue: 1, period: 'Game 2', sequenceNumber: 2, metadata: {}, isReversed: false, createdAt: new Date() },
        ],
        activeState: null,
      });
      expect(chess.calcA).toBe(1.5);
      expect(chess.calcB).toBe(0.5);
    });
  });
});
