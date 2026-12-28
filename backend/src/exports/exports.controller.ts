import {
  Body,
  Controller,
  Get,
  Logger,
  Param,
  Post,
  Query,
  Res,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiProduces, ApiTags } from '@nestjs/swagger';
import { Response } from 'express';
import { Role } from '@prisma/client';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { ExportQueryDto } from './dto/export-query.dto';
import { ExportsService } from './exports.service';
import { ExcelBuilderService, GeneratedExcelFile } from './excel-builder.service';

const XLSX_MIME =
  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

@ApiTags('Exports')
@ApiBearerAuth()
@ApiProduces(XLSX_MIME)
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('exports')
export class ExportsController {
  private readonly logger = new Logger(ExportsController.name);

  constructor(
    private readonly exportsService: ExportsService,
    private readonly excelBuilder: ExcelBuilderService,
  ) {}

  private async sendTempExcel(res: Response, file: GeneratedExcelFile): Promise<void> {
    // Delete temp file on abort, client disconnect, finish, or download error.
    res.once('close', () => {
      void file.cleanup();
    });

    res.setHeader('Content-Type', XLSX_MIME);
    res.setHeader(
      'Content-Disposition',
      `attachment; filename="${file.downloadName}"`,
    );
    res.setHeader('X-Content-Type-Options', 'nosniff');
    res.setHeader('Cache-Control', 'no-store, no-cache, must-revalidate, private');
    res.setHeader('Pragma', 'no-cache');

    await new Promise<void>((resolve, reject) => {
      res.download(file.filePath, file.downloadName, (err) => {
        void file.cleanup();
        if (err) {
          this.logger.warn(`Excel download failed (${file.downloadName}): ${err.message}`);
          if (!res.headersSent) {
            return reject(err);
          }
        }
        resolve();
      });
    });
  }

  @Post('table')
  @ApiOperation({
    summary: 'Export a filtered client table as a professionally styled Excel (.xlsx) with auto-fitted column widths',
  })
  async exportTable(
    @Body()
    body: {
      title?: string;
      filename?: string;
      headers: string[];
      rows: unknown[][];
    },
    @Res() res: Response,
  ): Promise<void> {
    const headers = Array.isArray(body?.headers) ? body.headers.map(String).slice(0, 30) : [];
    const rawRows = Array.isArray(body?.rows) ? body.rows.slice(0, 5000) : [];
    const columns = headers.map((header, idx) => ({ header, key: `c${idx}` }));
    const rows = rawRows.map((r) => {
      const obj: Record<string, unknown> = {};
      headers.forEach((_, idx) => {
        obj[`c${idx}`] = Array.isArray(r) ? r[idx] : '';
      });
      return obj;
    });
    const title = typeof body?.title === 'string' && body.title.trim() ? body.title.trim() : 'Playxera Report';
    const file = await this.excelBuilder.buildTempWorkbook(
      [
        {
          name: title.slice(0, 31),
          title,
          subtitle: `Records: ${rows.length} | Generated: ${new Date().toISOString().slice(0, 16).replace('T', ' ')} UTC`,
          columns,
          rows,
        },
      ],
      typeof body?.filename === 'string' && body.filename.trim() ? body.filename.trim() : 'playxera_report',
    );
    await this.sendTempExcel(res, file);
  }

  // ---------------- ORGANIZER ----------------

  @Get('organizer/tournaments')
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Export authorized organizer tournaments as Excel (.xlsx)' })
  async exportOrganizerTournaments(
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Query() query: ExportQueryDto,
    @Res() res: Response,
  ): Promise<void> {
    const file = await this.exportsService.exportOrganizerTournaments(userId, role, query);
    await this.sendTempExcel(res, file);
  }

  @Get('organizer/tournaments/:tournamentId/report')
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({
    summary:
      'Export sport-specific tournament report (Team Registration, Player List, Live Scoring, Match Results; no payment/attendance)',
  })
  async exportTournamentReport(
    @Param('tournamentId') tournamentId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Query() query: ExportQueryDto,
    @Res() res: Response,
  ): Promise<void> {
    const file = await this.exportsService.exportTournamentReport(
      tournamentId,
      userId,
      role,
      query,
    );
    await this.sendTempExcel(res, file);
  }

  @Get('organizer/sports/:sportIdentifier/report')
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({
    summary:
      'Export separate sport-specific Excel report for an organizer by sport ID, slug, or name (Team Registration, Player List, Live Scoring, Match Results)',
  })
  async exportOrganizerSportReport(
    @Param('sportIdentifier') sportIdentifier: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Query() query: ExportQueryDto,
    @Res() res: Response,
  ): Promise<void> {
    const file = await this.exportsService.exportOrganizerSportReport(
      sportIdentifier,
      userId,
      role,
      query,
    );
    await this.sendTempExcel(res, file);
  }

  // ---------------- GROUND OWNER ----------------

  @Get('ground-owner/grounds')
  @Roles(Role.GROUND_OWNER, Role.ADMIN)
  @ApiOperation({ summary: 'Export authorized ground owner venues as Excel (.xlsx)' })
  async exportGroundOwnerGrounds(
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Query() query: ExportQueryDto,
    @Res() res: Response,
  ): Promise<void> {
    const file = await this.exportsService.exportGroundOwnerGrounds(userId, role, query);
    await this.sendTempExcel(res, file);
  }

  @Get('ground-owner/bookings')
  @Roles(Role.GROUND_OWNER, Role.ADMIN)
  @ApiOperation({
    summary:
      'Export full Ground Owner report (Summary, Bookings, Player Details, Date-wise Schedule, Time Slot Schedule, Payment Report, Cancellations & Refunds)',
  })
  async exportGroundOwnerBookings(
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Query() query: ExportQueryDto,
    @Res() res: Response,
  ): Promise<void> {
    const file = await this.exportsService.exportGroundOwnerBookings(userId, role, query);
    await this.sendTempExcel(res, file);
  }

  @Get('ground-owner/schedule')
  @Roles(Role.GROUND_OWNER, Role.ADMIN)
  @ApiOperation({
    summary: 'Export Date-wise and Time Slot schedules for authorized grounds as Excel (.xlsx)',
  })
  async exportGroundOwnerSchedule(
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Query() query: ExportQueryDto,
    @Res() res: Response,
  ): Promise<void> {
    const file = await this.exportsService.exportGroundOwnerSchedule(userId, role, query);
    await this.sendTempExcel(res, file);
  }

  @Get('ground-owner/payments')
  @Roles(Role.GROUND_OWNER, Role.ADMIN)
  @ApiOperation({
    summary: 'Export Payment Report and Cancellations/Refunds for authorized grounds as Excel (.xlsx)',
  })
  async exportGroundOwnerPayments(
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Query() query: ExportQueryDto,
    @Res() res: Response,
  ): Promise<void> {
    const file = await this.exportsService.exportGroundOwnerPayments(userId, role, query);
    await this.sendTempExcel(res, file);
  }

  // ---------------- ACADEMY OWNER ----------------
  // Note: Prisma Role enum has no ACADEMY_OWNER; academies are owned by
  // ORGANIZER / GROUND_OWNER (or ADMIN) and strictly checked against academy.ownerId.

  @Get('academy-owner/academies')
  @Roles(Role.ORGANIZER, Role.GROUND_OWNER, Role.ADMIN)
  @ApiOperation({ summary: 'Export authorized academies overview as Excel (.xlsx)' })
  async exportAcademyOwnerAcademies(
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Query() query: ExportQueryDto,
    @Res() res: Response,
  ): Promise<void> {
    const file = await this.exportsService.exportAcademyOwnerAcademies(userId, role, query);
    await this.sendTempExcel(res, file);
  }

  @Get('academy-owner/academies/:academyId/report')
  @Roles(Role.ORGANIZER, Role.GROUND_OWNER, Role.ADMIN)
  @ApiOperation({
    summary:
      'Export full report for an authorized academy (Summary, Students, Sessions, Coaches, Attendance)',
  })
  async exportAcademyReport(
    @Param('academyId') academyId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Query() query: ExportQueryDto,
    @Res() res: Response,
  ): Promise<void> {
    const file = await this.exportsService.exportAcademyReport(
      academyId,
      userId,
      role,
      query,
    );
    await this.sendTempExcel(res, file);
  }
}
