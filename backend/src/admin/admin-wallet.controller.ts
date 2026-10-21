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
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import {
  AdminProcessWithdrawalDto,
  AdminWalletAdjustmentDto,
} from '../wallet/dto/wallet.dto';
import { Role, WithdrawalStatus } from '@prisma/client';

@ApiTags('Admin Wallet')
@Controller('admin/wallet')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
export class AdminWalletController {
  constructor(private readonly walletService: WalletService) {}

  @Get('summary')
  @ApiOperation({ summary: 'Get platform-wide wallet ledger and liability summary' })
  async getSummary() {
    const summary = await this.walletService.adminGetSummary();
    return { data: summary };
  }

  @Get('wallets')
  @ApiOperation({ summary: 'List all user wallets with search, balance and pagination' })
  @ApiQuery({ name: 'search', required: false })
  @ApiQuery({ name: 'page', required: false, type: Number })
  @ApiQuery({ name: 'limit', required: false, type: Number })
  async getWallets(
    @Query('search') search?: string,
    @Query('page') page?: number,
    @Query('limit') limit?: number,
  ) {
    const result = await this.walletService.adminGetWallets({ search, page, limit });
    return { data: result };
  }

  @Get('transactions/:userId')
  @ApiOperation({ summary: 'Get full transaction ledger for a specific user' })
  @ApiQuery({ name: 'page', required: false, type: Number })
  @ApiQuery({ name: 'limit', required: false, type: Number })
  async getUserTransactions(
    @Param('userId') userId: string,
    @Query('page') page?: number,
    @Query('limit') limit?: number,
  ) {
    const result = await this.walletService.adminGetUserTransactions(userId, page, limit);
    return { data: result };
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
  async adjustWallet(
    @Body() dto: AdminWalletAdjustmentDto,
    @CurrentUser('id') adminId: string,
  ) {
    const result = await this.walletService.adminAdjustWallet(dto, adminId);
    return result;
  }
}
