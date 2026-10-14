import {
  Controller,
  Get,
  Post,
  Patch,
  Body,
  Param,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth, ApiQuery } from '@nestjs/swagger';
import { WalletService } from '../wallet/wallet.service';
import { OptionalJwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import {
  AdminProcessWithdrawalDto,
  AdminWalletAdjustmentDto,
} from '../wallet/dto/wallet.dto';
import { WithdrawalStatus } from '@prisma/client';

@ApiTags('Admin Wallet')
@Controller('admin/wallet')
@ApiBearerAuth()
@UseGuards(OptionalJwtAuthGuard)
export class AdminWalletController {
  constructor(private readonly walletService: WalletService) {}

  @Get('summary')
  @ApiOperation({ summary: 'Get platform-wide wallet ledger and liability summary' })
  async getSummary() {
    const summary = await this.walletService.adminGetSummary();
    return { data: summary };
  }

  @Get('withdrawals')
  @ApiOperation({ summary: 'List withdrawal requests for admin review' })
  @ApiQuery({ name: 'status', required: false, enum: WithdrawalStatus })
  async getWithdrawals(@Query('status') status?: WithdrawalStatus) {
    const list = await this.walletService.adminGetWithdrawals(status);
    return { data: list };
  }

  @Patch('withdrawals/:id')
  @ApiOperation({ summary: 'Approve or reject a player withdrawal request' })
  async processWithdrawal(
    @Param('id') id: string,
    @Body() dto: AdminProcessWithdrawalDto,
  ) {
    const result = await this.walletService.adminProcessWithdrawal(id, dto);
    return result;
  }

  @Post('adjust')
  @ApiOperation({ summary: 'Admin authorized financial adjustment with recorded reason' })
  async adjustWallet(@Body() dto: AdminWalletAdjustmentDto) {
    const result = await this.walletService.adminAdjustWallet(dto);
    return result;
  }
}
