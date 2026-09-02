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
import { GameRulesService } from './game-rules.service';
import { CreateGameRuleDto } from './dto/create-game-rule.dto';
import { UpdateGameRuleDto } from './dto/update-game-rule.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';

@ApiTags('Game Rules')
@Controller()
export class GameRulesController {
  constructor(private readonly gameRulesService: GameRulesService) {}

  @Get('sports/:sportId/rules')
  @ApiOperation({ summary: 'Get published game rules for a specific sport' })
  @ApiQuery({ name: 'ruleType', required: false })
  async findBySport(
    @Param('sportId') sportId: string,
    @Query('ruleType') ruleType?: string,
  ) {
    const rules = await this.gameRulesService.findBySport(sportId, ruleType);
    return { data: rules };
  }

  @Post('sports/:sportId/rules')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Create new game rule for a sport (ADMIN only)' })
  async createForSport(
    @Param('sportId') sportId: string,
    @Body() dto: CreateGameRuleDto,
  ) {
    dto.sportId = sportId;
    const rule = await this.gameRulesService.create(dto);
    return {
      message: 'Game rule created successfully',
      data: rule,
    };
  }

  @Get('rules/:id')
  @ApiOperation({ summary: 'Get game rule details by ID' })
  async findOne(@Param('id') id: string) {
    const rule = await this.gameRulesService.findOne(id);
    return { data: rule };
  }

  @Patch('rules/:id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Update game rule (ADMIN only)' })
  async update(@Param('id') id: string, @Body() dto: UpdateGameRuleDto) {
    const rule = await this.gameRulesService.update(id, dto);
    return {
      message: 'Game rule updated successfully',
      data: rule,
    };
  }

  @Delete('rules/:id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Deactivate game rule (ADMIN only)' })
  async remove(@Param('id') id: string) {
    const rule = await this.gameRulesService.remove(id);
    return {
      message: 'Game rule deleted successfully',
      data: rule,
    };
  }
}
