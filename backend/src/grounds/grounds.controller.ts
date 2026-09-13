import {
  Controller,
  Get,
  Post,
  Put,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
} from '@nestjs/common';
import { GroundsService } from './grounds.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';

@Controller('grounds')
export class GroundsController {
  constructor(private readonly groundsService: GroundsService) {}

  @Get()
  async findAll(
    @Query('city') city?: string,
    @Query('groundType') groundType?: string,
    @Query('search') search?: string,
  ) {
    const grounds = await this.groundsService.findAll({ city, groundType, search });
    return {
      data: grounds,
    };
  }

  @Get(':id')
  async findOne(@Param('id') id: string) {
    const ground = await this.groundsService.findOne(id);
    return {
      data: ground,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN, Role.ORGANIZER)
  @Post()
  async create(@Body() body: any) {
    const ground = await this.groundsService.create(body);
    return {
      message: 'Ground created successfully',
      data: ground,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN, Role.ORGANIZER)
  @Put(':id')
  async update(@Param('id') id: string, @Body() body: any) {
    const ground = await this.groundsService.update(id, body);
    return {
      message: 'Ground updated successfully',
      data: ground,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @Delete(':id')
  async remove(@Param('id') id: string) {
    await this.groundsService.remove(id);
    return {
      message: 'Ground removed successfully',
    };
  }
}
