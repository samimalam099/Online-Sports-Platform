import {
  Controller,
  Get,
  Post,
  Put,
  Patch,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth, ApiQuery } from '@nestjs/swagger';
import { GroundsService } from './grounds.service';
import { CreateGroundDto } from './dto/create-ground.dto';
import { CreateGroundBookingDto } from './dto/create-ground-booking.dto';
import { JwtAuthGuard, OptionalJwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '@prisma/client';

@ApiTags('Grounds')
@Controller('grounds')
export class GroundsController {
  constructor(private readonly groundsService: GroundsService) {}

  @Get()
  @ApiOperation({ summary: 'List and filter active grounds' })
  @ApiQuery({ name: 'city', required: false })
  @ApiQuery({ name: 'groundType', required: false })
  @ApiQuery({ name: 'search', required: false })
  @ApiQuery({ name: 'latitude', required: false })
  @ApiQuery({ name: 'longitude', required: false })
  @ApiQuery({ name: 'radius', required: false })
  async findAll(
    @Query('city') city?: string,
    @Query('groundType') groundType?: string,
    @Query('search') search?: string,
    @Query('latitude') latitude?: string,
    @Query('longitude') longitude?: string,
    @Query('radius') radius?: string,
  ) {
    const grounds = await this.groundsService.findAll({
      city,
      groundType,
      search,
      latitude: latitude ? parseFloat(latitude) : undefined,
      longitude: longitude ? parseFloat(longitude) : undefined,
      radius: radius ? parseFloat(radius) : undefined,
    });
    return {
      data: grounds,
    };
  }

  @Get('nearby')
  @ApiOperation({ summary: 'Get nearby sports grounds by coordinates' })
  @ApiQuery({ name: 'latitude', required: true })
  @ApiQuery({ name: 'longitude', required: true })
  @ApiQuery({ name: 'radius', required: false })
  async getNearby(
    @Query('latitude') latitude: string,
    @Query('longitude') longitude: string,
    @Query('radius') radius?: string,
  ) {
    const grounds = await this.groundsService.findAll({
      latitude: parseFloat(latitude),
      longitude: parseFloat(longitude),
      radius: radius ? parseFloat(radius) : 25,
    });
    return {
      data: grounds,
    };
  }

  @UseGuards(OptionalJwtAuthGuard)
  @Get('user/bookings')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current user ground bookings' })
  async getUserBookings(@CurrentUser('id') currentUserId?: string) {
    if (!currentUserId) {
      return { data: [] };
    }
    const bookings = await this.groundsService.getUserBookings(currentUserId);
    return {
      data: bookings,
    };
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get ground details by ID' })
  async findOne(@Param('id') id: string) {
    const ground = await this.groundsService.findOne(id);
    return {
      data: ground,
    };
  }

  @Get(':id/slots')
  @ApiOperation({ summary: 'Get available time slots for a ground on a given date' })
  @ApiQuery({ name: 'date', required: false, example: '2026-10-15' })
  async getSlots(@Param('id') id: string, @Query('date') date?: string) {
    const slots = await this.groundsService.getSlots(id, date);
    return {
      data: slots,
    };
  }

  @Get(':id/resources')
  @ApiOperation({ summary: 'Get bookable resources for a ground' })
  async getResources(@Param('id') id: string) {
    const resources = await this.groundsService.getResources(id);
    return { data: resources };
  }

  @Get(':id/cancellation-policy')
  @ApiOperation({ summary: 'Get venue cancellation policy' })
  async getCancellationPolicy(@Param('id') id: string) {
    const policy = await this.groundsService.getCancellationPolicy(id);
    return { data: policy };
  }

  @Get(':id/equipments')
  @ApiOperation({ summary: 'Get available equipment for rent at a ground' })
  async getEquipments(@Param('id') id: string) {
    const equipments = await this.groundsService.getEquipments(id);
    return { data: equipments };
  }

  @Get(':id/reviews')
  @ApiOperation({ summary: 'Get user reviews for a ground' })
  async getReviews(@Param('id') id: string) {
    const reviews = await this.groundsService.getReviews(id);
    return { data: reviews };
  }


  @UseGuards(JwtAuthGuard)
  @Post(':id/bookings')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create a ground slot booking for current user' })
  async createBooking(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @Body() dto: CreateGroundBookingDto,
  ) {
    const booking = await this.groundsService.createBooking(userId, id, dto);
    return {
      message: 'Ground slot booked successfully',
      data: booking,
    };
  }

  @UseGuards(JwtAuthGuard)
  @Patch('bookings/:bookingId/cancel')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Cancel current user ground booking' })
  async cancelBooking(
    @Param('bookingId') bookingId: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    const booking = await this.groundsService.cancelBooking(userId, role, bookingId);
    return {
      message: 'Booking cancelled successfully',
      data: booking,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.GROUND_OWNER, Role.ADMIN)
  @Get('my')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current ground owner registered grounds' })
  async getMyGrounds(@CurrentUser('id') userId: string) {
    const grounds = await this.groundsService.findMyGrounds(userId);
    return {
      data: grounds,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.GROUND_OWNER, Role.ADMIN)
  @Patch(':id/submit-verification')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Resubmit a rejected ground for admin verification' })
  async submitForVerification(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
  ) {
    const ground = await this.groundsService.submitForVerification(id, userId);
    return {
      message: 'Ground submitted for verification successfully',
      data: ground,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN, Role.ORGANIZER, Role.GROUND_OWNER)
  @Post()
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create a new ground (ADMIN, ORGANIZER & GROUND_OWNER)' })
  async create(
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Body() dto: CreateGroundDto,
  ) {
    const ground = await this.groundsService.create(dto, userId, role);
    return {
      message: 'Ground created successfully',
      data: ground,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN, Role.ORGANIZER, Role.GROUND_OWNER)
  @Put(':id')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update ground details (ADMIN, ORGANIZER & GROUND_OWNER)' })
  async update(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
    @Body() dto: Partial<CreateGroundDto>,
  ) {
    const ground = await this.groundsService.update(id, dto, userId, role);
    return {
      message: 'Ground updated successfully',
      data: ground,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @Delete(':id')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Delete ground (ADMIN only)' })
  async remove(@Param('id') id: string) {
    await this.groundsService.remove(id);
    return {
      message: 'Ground removed successfully',
    };
  }
}
