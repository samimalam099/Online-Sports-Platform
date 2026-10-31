import {
  Controller,
  Get,
  Post,
  Put,
  Patch,
  Delete,
  Param,
  Body,
  Query,
  UseGuards,
  UseInterceptors,
  UploadedFile,
  BadRequestException,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth, ApiConsumes, ApiBody } from '@nestjs/swagger';
import { FileInterceptor } from '@nestjs/platform-express';
import { extname, join } from 'path';
import * as fs from 'fs';
// eslint-disable-next-line @typescript-eslint/no-var-requires
const multer = require('multer');
import { AcademiesService } from './academies.service';
import { AcademyMembershipService } from './academy-membership.service';
import { AcademySessionService } from './academy-session.service';
import { CreateAcademyDto } from './dto/create-academy.dto';
import { UpdateAcademyDto } from './dto/update-academy.dto';
import { AcademyFilterDto } from './dto/academy-filter.dto';
import { AddAcademySportDto } from './dto/add-academy-sport.dto';
import { JoinAcademyDto } from './dto/academy-membership.dto';
import { CreateAcademySessionDto } from './dto/academy-session.dto';
import { JwtAuthGuard, OptionalJwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '@prisma/client';

@ApiTags('Academies')
@Controller('academies')
export class AcademiesController {
  constructor(
    private readonly academiesService: AcademiesService,
    private readonly membershipService: AcademyMembershipService,
    private readonly sessionService: AcademySessionService,
  ) {}

  @Get()
  @ApiOperation({ summary: 'Discover academies with search, location radius, and filters' })
  async findAll(@Query() filter: AcademyFilterDto) {
    const result = await this.academiesService.findAll(filter);
    return {
      data: result.data,
      meta: result.meta,
    };
  }

  @UseGuards(OptionalJwtAuthGuard)
  @Get('my')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current owner registered academies' })
  async getMyAcademies(
    @CurrentUser('id') currentUserId?: string,
    @Query('userId') queryUserId?: string,
  ) {
    const userId = currentUserId || queryUserId || 'system-user-id';
    const academies = await this.academiesService.findMyAcademies(userId);
    return {
      data: academies,
    };
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get academy details by ID or slug' })
  async findOne(@Param('id') id: string) {
    const academy = await this.academiesService.findOne(id);
    return { data: academy };
  }

  @UseGuards(JwtAuthGuard)
  @Post('upload')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Upload academy photo (JPG, PNG, WebP)' })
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
          const uploadDir = join(process.cwd(), 'uploads', 'academies');
          if (!fs.existsSync(uploadDir)) {
            fs.mkdirSync(uploadDir, { recursive: true });
          }
          cb(null, uploadDir);
        },
        filename: (_req: any, file: any, cb: any) => {
          const uniqueSuffix = `${Date.now()}-${Math.round(Math.random() * 1e9)}`;
          const rawExt = extname(file.originalname).toLowerCase();
          const cleanExt = ['.jpg', '.jpeg', '.png', '.webp'].includes(rawExt) ? rawExt : '.jpg';
          cb(null, `academy-${uniqueSuffix}${cleanExt}`);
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
  uploadPhoto(@UploadedFile() file: any) {
    if (!file) {
      throw new BadRequestException('No photo file provided');
    }
    return {
      url: `/uploads/academies/${file.filename}`,
      filename: file.filename,
      message: 'Photo uploaded successfully',
    };
  }

  @Post()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Create new academy' })
  async create(
    @CurrentUser('id') currentUserId: string,
    @CurrentUser('role') currentRole: Role,
    @Body() dto: CreateAcademyDto,
  ) {
    const academy = await this.academiesService.create(currentUserId, dto, currentRole);
    return {
      message: 'Academy created successfully',
      data: academy,
    };
  }

  @Patch(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Update academy details' })
  async update(
    @Param('id') id: string,
    @CurrentUser('id') currentUserId: string,
    @CurrentUser('role') currentRole: Role,
    @Body() dto: UpdateAcademyDto,
  ) {
    const academy = await this.academiesService.update(id, currentUserId, currentRole, dto);
    return {
      message: 'Academy updated successfully',
      data: academy,
    };
  }

  @Delete(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN, Role.GROUND_OWNER)
  @ApiOperation({ summary: 'Deactivate academy (ORGANIZER, GROUND_OWNER & ADMIN)' })
  async remove(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    const academy = await this.academiesService.remove(id, userId, role);
    return {
      message: 'Academy deactivated successfully',
      data: academy,
    };
  }

  // Academy Sport Management
  @Post(':id/sports')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN, Role.GROUND_OWNER)
  @ApiOperation({ summary: 'Add supported sport to academy (ORGANIZER, GROUND_OWNER & ADMIN)' })
  async addSport(
    @Param('id') academyId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Body() dto: AddAcademySportDto,
  ) {
    const res = await this.academiesService.addSport(
      academyId,
      userId,
      role,
      dto.sportId,
    );
    return {
      message: 'Sport added to academy successfully',
      data: res,
    };
  }

  @Delete(':id/sports/:sportId')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN, Role.GROUND_OWNER)
  @ApiOperation({ summary: 'Remove supported sport from academy (ORGANIZER & ADMIN)' })
  async removeSport(
    @Param('id') academyId: string,
    @Param('sportId') sportId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    const res = await this.academiesService.removeSport(
      academyId,
      userId,
      role,
      sportId,
    );
    return {
      message: 'Sport removed from academy successfully',
      data: res,
    };
  }

  // Academy Coach Management
  @Post(':id/coaches/:coachId')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN, Role.GROUND_OWNER)
  @ApiOperation({ summary: 'Add coach to academy (ORGANIZER & ADMIN)' })
  async addCoach(
    @Param('id') academyId: string,
    @Param('coachId') coachId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Body('role') coachRole?: string,
  ) {
    const res = await this.academiesService.addCoach(
      academyId,
      userId,
      role,
      coachId,
      coachRole,
    );
    return {
      message: 'Coach added to academy successfully',
      data: res,
    };
  }

  @Delete(':id/coaches/:coachId')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN, Role.GROUND_OWNER)
  @ApiOperation({ summary: 'Remove coach from academy (ORGANIZER & ADMIN)' })
  async removeCoach(
    @Param('id') academyId: string,
    @Param('coachId') coachId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    const res = await this.academiesService.removeCoach(
      academyId,
      userId,
      role,
      coachId,
    );
    return {
      message: 'Coach removed from academy successfully',
      data: res,
    };
  }

  // Academy Membership APIs
  @UseGuards(OptionalJwtAuthGuard)
  @Get('me/memberships')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current player academy memberships' })
  async getMyMemberships(
    @CurrentUser('id') userId?: string,
    @Query('userId') queryUserId?: string,
  ) {
    const targetUserId = userId || queryUserId || '';
    const memberships = await this.membershipService.getPlayerMemberships(targetUserId);
    return { data: memberships };
  }

  @UseGuards(JwtAuthGuard)
  @Patch('me/memberships/:membershipId/leave')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Leave an academy (PLAYER only)' })
  async leaveAcademy(
    @CurrentUser('id') userId: string,
    @Param('membershipId') membershipId: string,
  ) {
    const membership = await this.membershipService.leaveAcademy(userId, membershipId);
    return {
      message: 'Left academy successfully',
      data: membership,
    };
  }

  @Post(':id/join')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Join an academy' })
  async joinAcademy(
    @Param('id') academyId: string,
    @CurrentUser('id') userId: string,
    @Body() dto: JoinAcademyDto,
  ) {
    const membership = await this.membershipService.joinAcademy(
      academyId,
      userId,
      dto,
    );
    return {
      message: 'Academy membership request submitted successfully',
      data: membership,
    };
  }

  @Post(':id/memberships')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Join an academy membership alias' })
  async joinAcademyAlias(
    @Param('id') academyId: string,
    @CurrentUser('id') userId: string,
    @Body() dto: JoinAcademyDto,
  ) {
    return this.joinAcademy(academyId, userId, dto);
  }


  @Get(':id/members')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'List academy memberships' })
  async getMemberships(
    @Param('id') academyId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Query('status') status?: string,
    @Query('sportId') sportId?: string,
  ) {
    const memberships = await this.membershipService.getMemberships(
      academyId,
      userId,
      role,
      status,
      sportId,
    );
    return { data: memberships };
  }

  @Patch(':id/members/:membershipId/status')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN, Role.GROUND_OWNER)
  @ApiOperation({ summary: 'Approve or reject academy membership (ORGANIZER & ADMIN)' })
  async updateMembershipStatus(
    @Param('id') academyId: string,
    @Param('membershipId') membershipId: string,
    @Body('status') status: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    const membership = await this.membershipService.updateMembershipStatus(
      academyId,
      membershipId,
      status,
      userId,
      role,
    );
    return {
      message: `Membership status updated to ${status}`,
      data: membership,
    };
  }

  // Sessions / Classes APIs
  @Get(':id/sessions')
  @ApiOperation({ summary: 'Get active training sessions/classes for an academy' })
  async getSessions(@Param('id') academyId: string) {
    const sessions = await this.sessionService.getSessions(academyId);
    return { data: sessions };
  }

  @Post(':id/sessions')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN, Role.GROUND_OWNER)
  @ApiOperation({ summary: 'Create academy training session/batch (ORGANIZER & ADMIN)' })
  async createSession(
    @Param('id') academyId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Body() dto: CreateAcademySessionDto,
  ) {
    const session = await this.sessionService.createSession(
      academyId,
      userId,
      role,
      dto,
    );
    return {
      message: 'Academy session created successfully',
      data: session,
    };
  }

  @Patch(':id/sessions/:sessionId')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN, Role.GROUND_OWNER)
  @ApiOperation({ summary: 'Update academy training session (ORGANIZER & ADMIN)' })
  async updateSession(
    @Param('id') academyId: string,
    @Param('sessionId') sessionId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Body() dto: Partial<CreateAcademySessionDto>,
  ) {
    const session = await this.sessionService.updateSession(
      academyId,
      sessionId,
      userId,
      role,
      dto,
    );
    return {
      message: 'Academy session updated successfully',
      data: session,
    };
  }

  @Delete(':id/sessions/:sessionId')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN, Role.GROUND_OWNER)
  @ApiOperation({ summary: 'Deactivate academy session (ORGANIZER & ADMIN)' })
  async removeSession(
    @Param('id') academyId: string,
    @Param('sessionId') sessionId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    const session = await this.sessionService.removeSession(
      academyId,
      sessionId,
      userId,
      role,
    );
    return {
      message: 'Academy session deactivated successfully',
      data: session,
    };
  }

  @Get(':id/cancellation-policy')
  @ApiOperation({ summary: 'Get academy booking & admission cancellation policy' })
  async getCancellationPolicy(@Param('id') id: string) {
    const policy = await this.academiesService.getCancellationPolicy(id);
    return { data: policy };
  }

  @Put(':id/cancellation-policy')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Update academy booking & admission cancellation policy' })
  async updateCancellationPolicy(
    @Param('id') id: string,
    @Body() dto: any,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: string,
  ) {
    const policy = await this.academiesService.updateCancellationPolicy(id, dto, userId, role);
    return {
      message: 'Academy booking policy updated successfully',
      data: policy,
    };
  }

  @Patch(':id/verification')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Update academy verification status (ADMIN only)' })
  async updateVerification(
    @Param('id') id: string,
    @Body('status') status: 'APPROVED' | 'VERIFIED' | 'REJECTED',
  ) {
    const academy = await this.academiesService.updateVerificationStatus(id, status);
    return {
      message: `Academy verification status updated to ${academy.verificationStatus}`,
      data: academy,
    };
  }

  @Get(':id/sessions/:sessionId/attendance')
  @ApiOperation({ summary: 'Get session attendance list' })
  async getSessionAttendance(
    @Param('id') id: string,
    @Param('sessionId') sessionId: string,
  ) {
    const data = await this.academiesService.getSessionAttendance(id, sessionId);
    return { data };
  }

  @Post(':id/sessions/:sessionId/attendance')
  @ApiOperation({ summary: 'Record session attendance' })
  async markSessionAttendance(
    @Param('id') id: string,
    @Param('sessionId') sessionId: string,
    @Body('records') records: any[],
  ) {
    const data = await this.academiesService.markSessionAttendance(id, sessionId, records || []);
    return { message: 'Attendance recorded successfully', data };
  }
}
