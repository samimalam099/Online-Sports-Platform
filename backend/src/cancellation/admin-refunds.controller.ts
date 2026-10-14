import {
  Controller,
  Get,
  Post,
  Param,
  Query,
  Body,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { Role } from '@prisma/client';
import { CancellationRefundService } from './cancellation-refund.service';
import { AdminReviewRefundDto } from './dto/admin-review-refund.dto';

@ApiTags('Admin Refunds')
@Controller('admin/refunds')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
@ApiBearerAuth()
export class AdminRefundsController {
  constructor(
    private readonly cancellationService: CancellationRefundService,
  ) {}

  @Get()
  @ApiOperation({
    summary: 'Admin list all cancellation requests and refund transactions',
  })
  async getRefunds(
    @Query('status') status?: string,
    @Query('page') page = '1',
    @Query('limit') limit = '20',
  ) {
    const pageNum = parseInt(page, 10);
    const limitNum = parseInt(limit, 10);
    return this.cancellationService.adminGetRefunds(status, pageNum, limitNum);
  }

  @Get(':id')
  @ApiOperation({
    summary: 'Admin get full detail of a cancellation and refund request',
  })
  async getRefundById(@Param('id') id: string) {
    return this.cancellationService.adminGetRefundById(id);
  }

  @Post(':id/review')
  @ApiOperation({
    summary:
      'Admin review and decision on exceptional cancellation/refund request',
  })
  async reviewRefund(
    @Param('id') id: string,
    @Body() dto: AdminReviewRefundDto,
    @Req() req: any,
  ) {
    const adminId = req.user.id || req.user.sub;
    return this.cancellationService.adminReviewRefund(id, adminId, dto);
  }
}
