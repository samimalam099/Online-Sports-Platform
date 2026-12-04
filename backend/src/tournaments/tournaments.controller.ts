import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Param,
  Body,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth, ApiQuery } from '@nestjs/swagger';
import { TournamentsService } from './tournaments.service';
import { TournamentRegistrationService } from './tournament-registration.service';
import { FixtureService } from './fixture.service';
import { StandingsService } from './standings.service';
import { CreateTournamentDto } from './dto/create-tournament.dto';
import { UpdateTournamentDto } from './dto/update-tournament.dto';
import { RegisterTeamDto } from './dto/register-team.dto';
import { UpdateTournamentStatusDto } from './dto/update-tournament-status.dto';
import { FileInterceptor } from '@nestjs/platform-express';
import { extname, join } from 'path';
import * as fs from 'fs';
// eslint-disable-next-line @typescript-eslint/no-var-requires
const multer = require('multer');
import { UseInterceptors, UploadedFile, BadRequestException } from '@nestjs/common';
import { ApiConsumes, ApiBody } from '@nestjs/swagger';
import { JwtAuthGuard, OptionalJwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '@prisma/client';

@ApiTags('Tournaments')
@Controller('tournaments')
export class TournamentsController {
  constructor(
    private readonly tournamentsService: TournamentsService,
    private readonly registrationService: TournamentRegistrationService,
    private readonly fixtureService: FixtureService,
    private readonly standingsService: StandingsService,
  ) {}

  @Get()
  @ApiOperation({ summary: 'List tournaments with search & filtering' })
  @ApiQuery({ name: 'sportId', required: false })
  @ApiQuery({ name: 'city', required: false })
  @ApiQuery({ name: 'status', required: false })
  @ApiQuery({ name: 'format', required: false })
  @ApiQuery({ name: 'search', required: false })
  @ApiQuery({ name: 'organizerId', required: false })
  @ApiQuery({ name: 'page', required: false })
  @ApiQuery({ name: 'limit', required: false })
  async findAll(
    @Query('sportId') sportId?: string,
    @Query('city') city?: string,
    @Query('status') status?: string,
    @Query('format') format?: string,
    @Query('search') search?: string,
    @Query('organizerId') organizerId?: string,
    @Query('page') page = '1',
    @Query('limit') limit = '20',
  ) {
    const pageNum = parseInt(page, 10) || 1;
    const limitNum = parseInt(limit, 10) || 20;

    const result = await this.tournamentsService.findAll(
      sportId,
      city,
      status,
      format,
      search,
      pageNum,
      limitNum,
      organizerId,
    );

    return {
      data: result.data,
      meta: result.meta,
    };
  }

  @Get('organizer/my-tournaments')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'List tournaments for current organizer' })
  async getMyOrganizerTournaments(
    @CurrentUser('id') currentUserId?: string,
    @Query('organizerId') organizerIdQuery?: string,
  ) {
    const orgId = currentUserId || organizerIdQuery;
    return this.tournamentsService.findOrganizerTournaments(orgId);
  }

  @Get('organizer/team-registrations')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'List pending team registrations for Organizer Dashboard' })
  async getOrganizerPendingRegistrations(
    @CurrentUser('id') currentUserId?: string,
    @Query('organizerId') organizerIdQuery?: string,
  ) {
    const userId = currentUserId || organizerIdQuery || '';
    const regs = await this.registrationService.getOrganizerPendingRegistrations(userId);
    return { data: regs };
  }

  @Get('organizer/registrations')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Alias for list pending team registrations for Organizer Dashboard' })
  async getOrganizerRegistrationsAlias(
    @CurrentUser('id') currentUserId?: string,
    @Query('organizerId') organizerIdQuery?: string,
  ) {
    const userId = currentUserId || organizerIdQuery || '';
    const regs = await this.registrationService.getOrganizerPendingRegistrations(userId);
    return { data: regs };
  }

  @Get('my-registrations')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'List team registrations for current logged-in user' })
  async getMyRegistrations(
    @CurrentUser('id') currentUserId?: string,
    @Query('userId') queryUserId?: string,
  ) {
    const userId = currentUserId || queryUserId || '';
    const regs = await this.registrationService.getUserRegistrations(userId);
    return { data: regs };
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get tournament details by ID or slug' })
  async findOne(@Param('id') id: string) {
    const tournament = await this.tournamentsService.findOne(id);
    return { data: tournament };
  }

  @Post('upload')
  @ApiOperation({ summary: 'Upload tournament front / banner photo (JPG, PNG, WebP)' })
  @ApiConsumes('multipart/form-data')
  @ApiBody({
    schema: {
      type: 'object',
      properties: {
        file: {
          type: 'string',
          format: 'binary',
        },
      },
    },
  })
  @UseInterceptors(
    FileInterceptor('file', {
      storage: multer.diskStorage({
        destination: (_req: any, _file: any, cb: any) => {
          const uploadDir = join(process.cwd(), 'uploads', 'tournaments');
          if (!fs.existsSync(uploadDir)) {
            fs.mkdirSync(uploadDir, { recursive: true });
          }
          cb(null, uploadDir);
        },
        filename: (_req: any, file: any, cb: any) => {
          const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
          const rawExt = extname(file.originalname).toLowerCase();
          const cleanExt = ['.jpg', '.jpeg', '.png', '.webp'].includes(rawExt) ? rawExt : '.jpg';
          cb(null, 'tournament-' + uniqueSuffix + cleanExt);
        },
      }),
      fileFilter: (_req: any, file: any, cb: any) => {
        const allowedMimes = ['image/jpeg', 'image/png', 'image/webp', 'image/jpg'];
        const allowedExts = ['.jpg', '.jpeg', '.png', '.webp'];
        const ext = extname(file.originalname).toLowerCase();
        if (allowedMimes.includes(file.mimetype) && allowedExts.includes(ext)) {
          cb(null, true);
        } else {
          cb(new BadRequestException('Only valid image files (JPEG, PNG, WebP) are allowed'), false);
        }
      },
      limits: { fileSize: 10 * 1024 * 1024 },
    }),
  )
  uploadTournamentImage(@UploadedFile() file: any) {
    if (!file) {
      throw new BadRequestException('No image file provided');
    }
    return {
      url: '/uploads/tournaments/' + file.filename,
      filename: file.filename,
      message: 'Tournament image uploaded successfully',
    };
  }

  @Post()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Create new tournament' })
  async create(
    @CurrentUser('id') currentUserId: string,
    @CurrentUser('role') currentRole: Role,
    @Body() dto: CreateTournamentDto,
  ) {
    const tournament = await this.tournamentsService.create(currentUserId, dto, currentRole);
    return {
      message: 'Tournament created successfully',
      data: tournament,
    };
  }

  @Patch(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN, Role.PLAYER, Role.COACH)
  @ApiOperation({ summary: 'Update tournament details (ORGANIZER & ADMIN)' })
  async update(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Body() dto: UpdateTournamentDto,
  ) {
    const tournament = await this.tournamentsService.update(id, userId, role, dto);
    return {
      message: 'Tournament updated successfully',
      data: tournament,
    };
  }

  @Patch(':id/status')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Update tournament status (ORGANIZER & ADMIN)' })
  async updateStatus(
    @Param('id') id: string,
    @CurrentUser('id') currentUserId: string | undefined,
    @CurrentUser('role') currentRole: Role | undefined,
    @Body() dto: UpdateTournamentStatusDto,
  ) {
    const userId = currentUserId || 'system-organizer';
    const role = currentRole || Role.ORGANIZER;
    const tournament = await this.tournamentsService.updateStatus(id, userId, role, dto.status);
    return {
      message: `Tournament status updated to ${dto.status}`,
      data: tournament,
    };
  }

  @Delete(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN, Role.PLAYER, Role.COACH)
  @ApiOperation({ summary: 'Delete tournament (ORGANIZER & ADMIN)' })
  async remove(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    const tournament = await this.tournamentsService.remove(id, userId, role);
    return {
      message: 'Tournament deleted successfully',
      data: tournament,
    };
  }

  @Post(':id/register')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Register team for a tournament' })
  async registerTeam(
    @Param('id') tournamentId: string,
    @CurrentUser('id') currentUserId: string | undefined,
    @CurrentUser('role') role: Role,
    @Body() dto: RegisterTeamDto,
  ) {
    const userId = currentUserId || 'system-user-id';
    const reg = await this.registrationService.registerTeam(
      tournamentId,
      dto.teamId,
      userId,
      role || Role.PLAYER,
    );
    return {
      message: 'Team registered for tournament successfully',
      data: reg,
    };
  }

  @Post(':id/register-captain-team')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Captain Team Registration for Tournament' })
  async registerCaptainTeam(
    @Param('id') tournamentId: string,
    @CurrentUser('id') currentUserId: string | undefined,
    @Body()
    dto: {
      teamName: string;
      captainName?: string;
      logo?: string;
      homeLocation?: string;
      playerUserIds: string[];
      rosterDetails?: any;
      paymentMethod?: string;
      paymentTransactionId?: string;
      amountPaid?: number;
    },
  ) {
    const userId = currentUserId || 'system-user-id';
    const reg = await this.registrationService.registerCaptainTeam(
      tournamentId,
      userId,
      dto,
    );
    return {
      message: 'Team registration submitted successfully. Pending organizer approval.',
      data: reg,
    };
  }

  @Get(':id/approved-teams')
  @ApiOperation({ summary: 'List officially APPROVED teams for tournament' })
  async getApprovedTeams(@Param('id') tournamentId: string) {
    const regs = await this.registrationService.getApprovedTeams(tournamentId);
    return { data: regs };
  }

  @Get(':id/registrations')
  @ApiOperation({ summary: 'List team registrations for tournament' })
  async getRegistrations(@Param('id') tournamentId: string) {
    const regs = await this.registrationService.getRegistrations(tournamentId);
    return { data: regs };
  }



  @Patch('registrations/:registrationId')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Approve or reject team registration directly by registrationId' })
  async updateRegistrationStatusDirect(
    @Param('registrationId') registrationId: string,
    @Body('status') status: 'APPROVED' | 'REJECTED' | 'CANCELLED',
    @Body('tournamentId') tournamentIdFromBody: string | undefined,
    @Body('rejectionReason') rejectionReason: string | undefined,
    @CurrentUser('id') currentUserId: string | undefined,
    @CurrentUser('role') role: Role,
  ) {
    const userId = currentUserId || 'system-organizer';
    const reg = await this.registrationService.updateRegistrationStatus(
      tournamentIdFromBody || '',
      registrationId,
      status,
      userId,
      role || Role.ORGANIZER,
      rejectionReason,
    );
    return {
      message: `Registration ${status.toLowerCase()} successfully`,
      data: reg,
    };
  }

  @Patch(':id/registrations/:registrationId')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Approve or reject team registration (Capacity Enforced)' })
  async updateRegistrationStatus(
    @Param('id') tournamentId: string,
    @Param('registrationId') registrationId: string,
    @Body('status') status: 'APPROVED' | 'REJECTED' | 'CANCELLED',
    @Body('rejectionReason') rejectionReason: string | undefined,
    @CurrentUser('id') currentUserId: string | undefined,
    @CurrentUser('role') role: Role,
  ) {
    const userId = currentUserId || 'system-organizer';
    const reg = await this.registrationService.updateRegistrationStatus(
      tournamentId,
      registrationId,
      status,
      userId,
      role || Role.ORGANIZER,
      rejectionReason,
    );
    return {
      message: `Registration ${status.toLowerCase()} successfully`,
      data: reg,
    };
  }

  @Post(':id/generate-fixtures')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Generate fixtures dynamically based on tournament format (ORGANIZER & ADMIN)' })
  async generateFixtures(
    @Param('id') tournamentId: string,
    @CurrentUser('id') currentUserId: string | undefined,
    @CurrentUser('role') currentUserRole: Role | undefined,
  ) {
    const userId = currentUserId || 'system-organizer';
    const role = currentUserRole || Role.ORGANIZER;
    const result = await this.fixtureService.generateFixtures(
      tournamentId,
      userId,
      role,
    );
    return {
      message: result.message,
      data: { count: result.count },
    };
  }

  @Post(':id/custom-fixture')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Organizer Manual Custom Fixture Creation' })
  async createCustomFixture(
    @Param('id') tournamentId: string,
    @Body()
    dto: {
      title?: string;
      teamAId?: string;
      teamBId?: string;
      teamAName?: string;
      teamBName?: string;
      scheduledAt?: string;
      venue?: string;
      roundOrGroup?: string;
      matchNumber?: number;
      tournamentGroupId?: string;
    },
  ) {
    if (!dto.teamAId || !dto.teamBId) {
      // Fallback lookup by team names if IDs not provided
      const approved = await this.fixtureService.getApprovedTeams(tournamentId);
      if (dto.teamAName && !dto.teamAId) {
        const foundA = approved.find((t) => t.name.toLowerCase() === dto.teamAName!.toLowerCase());
        if (foundA) dto.teamAId = foundA.id;
      }
      if (dto.teamBName && !dto.teamBId) {
        const foundB = approved.find((t) => t.name.toLowerCase() === dto.teamBName!.toLowerCase());
        if (foundB) dto.teamBId = foundB.id;
      }
    }
    return this.fixtureService.createCustomFixture(tournamentId, dto as any);
  }

  @Patch(':id/fixtures/:matchId')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Update fixture details (date, venue, teams, round, status)' })
  async updateFixture(
    @Param('id') tournamentId: string,
    @Param('matchId') matchId: string,
    @Body() dto: any,
  ) {
    const updated = await this.fixtureService.updateFixture(tournamentId, matchId, dto);
    return { success: true, data: updated };
  }

  @Delete(':id/fixtures/:matchId')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Delete a match fixture (ORGANIZER & ADMIN)' })
  async deleteFixture(
    @Param('id') tournamentId: string,
    @Param('matchId') matchId: string,
  ) {
    const result = await this.fixtureService.deleteFixture(tournamentId, matchId);
    return { success: true, data: result };
  }

  @Get(':id/fixtures')
  @ApiOperation({ summary: 'Get generated fixtures for tournament' })
  @ApiQuery({ name: 'round', required: false })
  @ApiQuery({ name: 'groupId', required: false })
  async getFixtures(
    @Param('id') tournamentId: string,
    @Query('round') round?: string,
    @Query('groupId') groupId?: string,
  ) {
    const roundNum = round ? parseInt(round, 10) : undefined;
    const fixtures = await this.fixtureService.getFixtures(
      tournamentId,
      roundNum,
      groupId,
    );
    return { data: fixtures };
  }

  @Get(':id/standings')
  @ApiOperation({ summary: 'Get standings and points table for tournament' })
  async getStandings(@Param('id') tournamentId: string) {
    const standings = await this.standingsService.getStandings(tournamentId);
    return { data: standings };
  }

  @Get(':id/groups/:groupId/standings')
  @ApiOperation({ summary: 'Get group standings for tournament group' })
  async getGroupStandings(
    @Param('id') tournamentId: string,
    @Param('groupId') groupId: string,
  ) {
    const standings = await this.standingsService.getStandings(tournamentId, groupId);
    return { data: standings };
  }

  @Get(':id/standings-adjustments')
  @ApiOperation({ summary: 'Get manual point-table adjustments' })
  async getStandingAdjustments(@Param('id') tournamentId: string) {
    const adjustments = await this.standingsService.getStandingAdjustments(tournamentId);
    return { data: adjustments };
  }

  @Post(':id/standings-adjustments')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Create a manual point-table adjustment (ORGANIZER & ADMIN)' })
  async createStandingAdjustment(
    @Param('id') tournamentId: string,
    @Body() dto: any,
  ) {
    const result = await this.standingsService.createStandingAdjustment(tournamentId, dto);
    return { success: true, data: result };
  }

  @Delete(':id/standings-adjustments/:adjustmentId')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Delete a manual point-table adjustment' })
  async deleteStandingAdjustment(@Param('adjustmentId') adjustmentId: string) {
    await this.standingsService.deleteStandingAdjustment(adjustmentId);
    return { success: true, message: 'Adjustment deleted' };
  }
}
