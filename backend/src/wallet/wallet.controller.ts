import { Controller, Get, Post, Body, Param, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { WalletService } from './wallet.service';
import { OptionalJwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@ApiTags('Wallet')
@Controller('wallet')
export class WalletController {
  constructor(private readonly walletService: WalletService) {}

  @Get()
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Get current user wallet balance and recent transactions' })
  async getWallet(@CurrentUser('id') currentUserId?: string) {
    const userId = currentUserId || 'system-user-id';
    const wallet = await this.walletService.getWallet(userId);
    return { data: wallet };
  }

  @Post('add-funds')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Add funds / top-up wallet' })
  async addFunds(
    @CurrentUser('id') currentUserId: string | undefined,
    @Body('amount') amount: number,
  ) {
    const userId = currentUserId || 'system-user-id';
    const wallet = await this.walletService.addFunds(userId, amount || 500);
    return {
      message: 'Funds added to Playxera Wallet successfully',
      data: wallet,
    };
  }

  @Post('pay-event-fee/:registrationId')
  @ApiBearerAuth()
  @UseGuards(OptionalJwtAuthGuard)
  @ApiOperation({ summary: 'Pay event entry fee using wallet' })
  async payEventFee(
    @CurrentUser('id') currentUserId: string | undefined,
    @Param('registrationId') registrationId: string,
  ) {
    const userId = currentUserId || 'system-user-id';
    const result = await this.walletService.payEventFee(userId, registrationId);
    return result;
  }
}
