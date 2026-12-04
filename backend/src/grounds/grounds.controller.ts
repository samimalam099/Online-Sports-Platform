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
  UseInterceptors,
  UploadedFile,
  BadRequestException,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth, ApiQuery, ApiConsumes, ApiBody } from '@nestjs/swagger';
import { FileInterceptor } from '@nestjs/platform-express';
import { extname, join } from 'path';
import * as fs from 'fs';
// eslint-disable-next-line @typescript-eslint/no-var-requires
const multer = require('multer');
import { GroundsService } from './grounds.service';
import { CreateGroundDto } from './dto/create-ground.dto';
import { UpdateGroundDto } from './dto/update-ground.dto';
import { CreateGroundBookingDto } from './dto/create-ground-booking.dto';
import { CreateGroundReservationDto } from './dto/create-ground-reservation.dto';
import { UpdateCancellationPolicyDto } from './dto/update-cancellation-policy.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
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
  @ApiQuery({ name: 'sport', required: false })
  @ApiQuery({ name: 'search', required: false })
  @ApiQuery({ name: 'ownerId', required: false })
  @ApiQuery({ name: 'latitude', required: false })
  @ApiQuery({ name: 'longitude', required: false })
  @ApiQuery({ name: 'radius', required: false })
  async findAll(
    @Query('city') city?: string,
    @Query('groundType') groundType?: string,
    @Query('sport') sport?: string,
    @Query('search') search?: string,
    @Query('ownerId') ownerId?: string,
    @Query('latitude') latitude?: string,
    @Query('longitude') longitude?: string,
    @Query('radius') radius?: string,
  ) {
    const grounds = await this.groundsService.findAll({
      city,
      groundType,
      sport,
      search,
      ownerId,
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

  @UseGuards(JwtAuthGuard)
  @Get('user/bookings')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current user ground bookings' })
  async getUserBookings(@CurrentUser('id') currentUserId: string) {
    const bookings = await this.groundsService.getUserBookings(currentUserId);
    return {
      data: bookings,
    };
  }

  @UseGuards(JwtAuthGuard)
  @Get('my')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current ground owner registered grounds' })
  async getMyGrounds(@CurrentUser('id') currentUserId: string) {
    const grounds = await this.groundsService.findMyGrounds(currentUserId);
    return {
      data: grounds,
    };
  }

  @UseGuards(JwtAuthGuard)
  @Get(':id/owner-bookings')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get ground bookings for ground owner' })
  async getOwnerBookings(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') role: Role,
  ) {
    const bookings = await this.groundsService.getOwnerBookings(id, userId, role);
    return { data: bookings };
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
  @ApiQuery({ name: 'resourceId', required: false, example: 'res_123' })
  async getSlots(
    @Param('id') id: string,
    @Query('date') date?: string,
    @Query('resourceId') resourceId?: string,
  ) {
    const slots = await this.groundsService.getSlots(id, date, resourceId);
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

  @Put(':id/cancellation-policy')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update venue booking & cancellation policy' })
  async updateCancellationPolicy(
    @Param('id') id: string,
    @Body() dto: UpdateCancellationPolicyDto,
    @CurrentUser('id') userId: string,
    @CurrentUser('role') userRole: string,
  ) {
    const policy = await this.groundsService.updateCancellationPolicy(id, dto, userId, userRole);
    return { data: policy, message: 'Ground booking policy updated successfully' };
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
  @Post(':id/reservations')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create a short-lived ground slot reservation' })
  async createReservation(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
    @Body() dto: CreateGroundReservationDto,
  ) {
    const reservation = await this.groundsService.createReservation(userId, id, dto);
    return { data: reservation };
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
    @CurrentUser('id') currentUserId: string,
    @CurrentUser('role') currentRole: Role,
    @Body() body?: any,
  ) {
    const userId = currentUserId || 'system-user-id';
    const role = currentRole || Role.PLAYER;
    const booking = await this.groundsService.cancelBooking(userId, role, bookingId, body?.reason);
    return {
      message: 'Booking cancelled successfully',
      data: booking,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @Delete('bookings/:bookingId')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Delete ground booking (ADMIN only)' })
  async deleteBooking(@Param('bookingId') bookingId: string) {
    const result = await this.groundsService.deleteBooking(bookingId);
    return {
      message: 'Booking deleted successfully',
      data: result,
    };
  }


  @UseGuards(JwtAuthGuard)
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

  @UseGuards(JwtAuthGuard)
  @Post('upload')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Upload ground photo (JPG, PNG, WebP)' })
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
          const uploadDir = join(process.cwd(), 'uploads', 'grounds');
          if (!fs.existsSync(uploadDir)) {
            fs.mkdirSync(uploadDir, { recursive: true });
          }
          cb(null, uploadDir);
        },
        filename: (_req: any, file: any, cb: any) => {
          const uniqueSuffix = `${Date.now()}-${Math.round(Math.random() * 1e9)}`;
          const rawExt = extname(file.originalname).toLowerCase();
          const cleanExt = ['.jpg', '.jpeg', '.png', '.webp'].includes(rawExt) ? rawExt : '.jpg';
          cb(null, `ground-${uniqueSuffix}${cleanExt}`);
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
      url: `/uploads/grounds/${file.filename}`,
      filename: file.filename,
      message: 'Photo uploaded successfully',
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN, Role.GROUND_OWNER)
  @Post()
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create a ground (Admin or Ground Owner)' })
  async create(
    @CurrentUser('id') currentUserId: string,
    @CurrentUser('role') role: Role,
    @Body() dto: CreateGroundDto,
  ) {
    const ownerId = role === Role.ADMIN ? dto.ownerId : currentUserId;
    if (role !== Role.ADMIN && !ownerId) {
      throw new BadRequestException('Authenticated ground owner ID is required');
    }
    const ground = await this.groundsService.create(dto, ownerId, role);
    return {
      message: 'Ground created successfully',
      data: ground,
    };
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN, Role.GROUND_OWNER)
  @Put(':id')
  @Patch(':id')
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update ground details' })
  async update(
    @Param('id') id: string,
    @CurrentUser('id') currentUserId: string,
    @CurrentUser('role') currentRole: Role,
    @Body() dto: UpdateGroundDto,
  ) {
    const ground = await this.groundsService.update(id, dto, currentUserId, currentRole);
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
