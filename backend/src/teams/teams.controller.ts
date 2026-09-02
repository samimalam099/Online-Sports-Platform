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
import { TeamsService } from './teams.service';
import { CreateTeamDto } from './dto/create-team.dto';
import { UpdateTeamDto } from './dto/update-team.dto';
import { AddTeamMemberDto } from './dto/add-team-member.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '@prisma/client';

@ApiTags('Teams')
@Controller('teams')
export class TeamsController {
  constructor(private readonly teamsService: TeamsService) {}

  @Get()
  @ApiOperation({ summary: 'List all teams with filtering & pagination' })
  @ApiQuery({ name: 'sportId', required: false })
  @ApiQuery({ name: 'city', required: false })
  @ApiQuery({ name: 'search', required: false })
  @ApiQuery({ name: 'page', required: false })
  @ApiQuery({ name: 'limit', required: false })
  async findAll(
    @Query('sportId') sportId?: string,
    @Query('city') city?: string,
    @Query('search') search?: string,
    @Query('page') page = '1',
    @Query('limit') limit = '20',
  ) {
    const pageNum = parseInt(page, 10) || 1;
    const limitNum = parseInt(limit, 10) || 20;

    const result = await this.teamsService.findAll(
      sportId,
      city,
      search,
      pageNum,
      limitNum,
    );

    return {
      data: result.data,
      meta: result.meta,
    };
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get team details by ID' })
  async findOne(@Param('id') id: string) {
    const team = await this.teamsService.findOne(id);
    return { data: team };
  }

  @Post()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Create new team (ORGANIZER & ADMIN)' })
  async create(@CurrentUser('id') userId: string, @Body() dto: CreateTeamDto) {
    const team = await this.teamsService.create(userId, dto);
    return {
      message: 'Team created successfully',
      data: team,
    };
  }

  @Patch(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Update team details (ORGANIZER & ADMIN)' })
  async update(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Body() dto: UpdateTeamDto,
  ) {
    const team = await this.teamsService.update(id, userId, role, dto);
    return {
      message: 'Team updated successfully',
      data: team,
    };
  }

  @Delete(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Delete team (ORGANIZER & ADMIN)' })
  async remove(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    const team = await this.teamsService.remove(id, userId, role);
    return {
      message: 'Team deleted successfully',
      data: team,
    };
  }

  @Post(':teamId/members')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Add player member to team roster (ORGANIZER & ADMIN)' })
  async addMember(
    @Param('teamId') teamId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Body() dto: AddTeamMemberDto,
  ) {
    const member = await this.teamsService.addMember(
      teamId,
      userId,
      role,
      dto.playerId,
    );
    return {
      message: 'Player added to team successfully',
      data: member,
    };
  }

  @Delete(':teamId/members/:playerId')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ORGANIZER, Role.ADMIN)
  @ApiOperation({ summary: 'Remove player member from team roster (ORGANIZER & ADMIN)' })
  async removeMember(
    @Param('teamId') teamId: string,
    @Param('playerId') playerId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    const member = await this.teamsService.removeMember(
      teamId,
      userId,
      role,
      playerId,
    );
    return {
      message: 'Player removed from team successfully',
      data: member,
    };
  }
}
