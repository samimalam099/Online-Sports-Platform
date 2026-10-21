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
import { SportsService } from './sports.service';
import { CreateSportDto } from './dto/create-sport.dto';
import { UpdateSportDto } from './dto/update-sport.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';

@ApiTags('Sports')
@Controller('sports')
export class SportsController {
  constructor(private readonly sportsService: SportsService) {}

  @Get()
  @ApiOperation({ summary: 'List all sports catalog with search & pagination' })
  @ApiQuery({ name: 'search', required: false, description: 'Search term for name or description' })
  @ApiQuery({ name: 'all', required: false, description: 'Set true to include inactive sports' })
  @ApiQuery({ name: 'page', required: false, description: 'Page number (default 1)' })
  @ApiQuery({ name: 'limit', required: false, description: 'Items per page (default 20)' })
  @ApiResponse({ status: 200, description: 'Return paginated sports catalog' })
  async findAll(
    @Query('search') search?: string,
    @Query('all') all?: string,
    @Query('page') page = '1',
    @Query('limit') limit = '20',
  ) {
    const activeOnly = all !== 'true';
    const pageNum = parseInt(page, 10) || 1;
    const limitNum = parseInt(limit, 10) || 20;

    const result = await this.sportsService.findAll(
      search,
      activeOnly,
      pageNum,
      limitNum,
    );

    return {
      data: result.data,
      meta: result.meta,
    };
  }

  @Get('news')
  @ApiOperation({ summary: 'Get latest sports news and tournament announcements' })
  async getSportsNews(@Query('sportId') sportId?: string) {
    const news = await this.sportsService.getSportsNews(sportId);
    return { data: news };
  }

  @Get(':identifier')
  @ApiOperation({ summary: 'Get sport details by ID or slug' })
  @ApiResponse({ status: 200, description: 'Return sport details with rules and achievements' })
  async findOne(@Param('identifier') identifier: string) {
    const sport = await this.sportsService.findOne(identifier);
    return { data: sport };
  }

  @Post()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Create new sport (ADMIN only)' })
  async create(@Body() dto: CreateSportDto) {
    const sport = await this.sportsService.create(dto);
    return {
      message: 'Sport created successfully',
      data: sport,
    };
  }

  @Patch(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Update sport properties (ADMIN only)' })
  async update(@Param('id') id: string, @Body() dto: UpdateSportDto) {
    const sport = await this.sportsService.update(id, dto);
    return {
      message: 'Sport updated successfully',
      data: sport,
    };
  }

  @Delete(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Deactivate a sport (ADMIN only)' })
  async remove(@Param('id') id: string) {
    const sport = await this.sportsService.remove(id);
    return {
      message: 'Sport deactivated successfully',
      data: sport,
    };
  }
}
