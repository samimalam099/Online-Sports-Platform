import {
  Controller,
  Get,
  Post,
  Delete,
  Patch,
  Body,
  Param,
  Query,
  Headers,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth, ApiQuery } from '@nestjs/swagger';
import { WalletService } from './wallet.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import {
  InitiateTopupDto,
  VerifyTopupDto,
  PayFromWalletDto,
  CreateWithdrawalDto,
  CreateBankAccountDto,
  SetWalletPinDto,
  VerifyWalletPinDto,
  UpdateWalletPinSettingsDto,
  TransferWalletDto,
} from './dto/wallet.dto';

@ApiTags('Wallet')
@Controller('wallet')
export class WalletController {
  constructor(private readonly walletService: WalletService) {}

  @Get()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get current user wallet balance, stats, and recent transactions' })
  @ApiQuery({ name: 'userId', required: false, type: String })
  async getWallet(
    @CurrentUser('id') currentUserId?: string,
    @Query('userId') queryUserId?: string,
  ) {
    const userId = currentUserId || queryUserId || 'system-user-id';
    return await this.walletService.getWallet(userId);
  }

  @Get('transactions')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get paginated and filtered wallet transaction history' })
  @ApiQuery({ name: 'category', required: false })
  @ApiQuery({ name: 'type', required: false, enum: ['CREDIT', 'DEBIT'] })
  @ApiQuery({ name: 'page', required: false, type: Number })
  @ApiQuery({ name: 'limit', required: false, type: Number })
  @ApiQuery({ name: 'userId', required: false, type: String })
  async getTransactions(
    @CurrentUser('id') currentUserId: string | undefined,
    @Query('userId') queryUserId?: string,
    @Query('category') category?: string,
    @Query('type') type?: string,
    @Query('page') page?: string,
    @Query('limit') limit?: string,
  ) {
    const userId = currentUserId || queryUserId || 'system-user-id';
    return await this.walletService.getTransactionHistory(userId, {
      category,
      type,
      page: page ? parseInt(page, 10) : 1,
      limit: limit ? parseInt(limit, 10) : 20,
    });
  }

  @Post('topup/initiate')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Initiate a wallet add-money order with payment gateway' })
  async initiateTopup(
    @CurrentUser('id') currentUserId: string | undefined,
    @Body() dto: InitiateTopupDto & { userId?: string },
  ) {
    const userId = currentUserId || dto.userId || 'system-user-id';
    return await this.walletService.initiateTopup(userId, dto);
  }

  @Post('topup/verify')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Verify payment gateway signature & credit wallet' })
  async verifyTopup(
    @CurrentUser('id') currentUserId: string | undefined,
    @Body() dto: VerifyTopupDto & { userId?: string },
  ) {
    const userId = currentUserId || dto.userId || 'system-user-id';
    return await this.walletService.verifyTopup(userId, dto);
  }

  @Post('pay')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Pay directly from wallet for ground booking, tournament, or coaching' })
  async payFromWallet(
    @CurrentUser('id') currentUserId: string | undefined,
    @Body() dto: PayFromWalletDto & { userId?: string },
  ) {
    const userId = currentUserId || dto.userId || 'system-user-id';
    return await this.walletService.payFromWallet(userId, dto);
  }

  @Post('transfer')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Transfer funds from wallet to another user by phone, email, or user ID' })
  async transferBalance(
    @CurrentUser('id') currentUserId: string | undefined,
    @Body() dto: TransferWalletDto & { userId?: string },
  ) {
    const userId = currentUserId || dto.userId || 'system-user-id';
    return await this.walletService.transferWalletBalance(userId, dto);
  }

  @Post('withdraw')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Submit a withdrawal request to bank account or UPI' })
  async requestWithdrawal(
    @CurrentUser('id') currentUserId: string | undefined,
    @Body() dto: CreateWithdrawalDto & { userId?: string },
  ) {
    const userId = currentUserId || dto.userId || 'system-user-id';
    return await this.walletService.requestWithdrawal(userId, dto);
  }

  @Get('withdrawals')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get user withdrawal requests and status history' })
  async getWithdrawals(
    @CurrentUser('id') currentUserId?: string,
    @Query('userId') queryUserId?: string,
  ) {
    const userId = currentUserId || queryUserId || 'system-user-id';
    return await this.walletService.getWithdrawals(userId);
  }

  @Get('bank-accounts')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get saved bank accounts and UPI payout destinations' })
  async getBankAccounts(
    @CurrentUser('id') currentUserId?: string,
    @Query('userId') queryUserId?: string,
  ) {
    const userId = currentUserId || queryUserId || 'system-user-id';
    return await this.walletService.getBankAccounts(userId);
  }

  @Post('bank-accounts')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Save a bank account or UPI ID for withdrawals' })
  async createBankAccount(
    @CurrentUser('id') currentUserId: string | undefined,
    @Body() dto: CreateBankAccountDto,
  ) {
    const userId = currentUserId || 'system-user-id';
    const account = await this.walletService.createBankAccount(userId, dto);
    return { message: 'Bank account saved successfully', data: account };
  }

  @Delete('bank-accounts/:id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Delete a saved bank account' })
  async deleteBankAccount(
    @CurrentUser('id') currentUserId: string | undefined,
    @Param('id') accountId: string,
  ) {
    const userId = currentUserId || 'system-user-id';
    const result = await this.walletService.deleteBankAccount(userId, accountId);
    return result;
  }

  // Simulated add-funds endpoint removed; use verified gateway payments.
  @Post('pay-event-fee/:registrationId')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Pay event entry fee using wallet' })
  async payEventFee(
    @CurrentUser('id') currentUserId: string | undefined,
    @Param('registrationId') registrationId: string,
  ) {
    const userId = currentUserId || 'system-user-id';
    return await this.walletService.payEventRegistrationFee(userId, registrationId);
  }

  @Get('pin/status')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get current user wallet PIN configuration status' })
  async getPinStatus(
    @CurrentUser('id') currentUserId: string | undefined,
    @Headers('x-user-id') headerUserId?: string,
    @Query('userId') queryUserId?: string,
  ) {
    const userId = currentUserId || headerUserId || queryUserId || 'system-user-id';
    const data = await this.walletService.getPinStatus(userId);
    return { data };
  }

  @Post('pin/set')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Set or update user wallet PIN (Player, Organizer, Ground Owner, Admin)' })
  async setWalletPin(
    @CurrentUser('id') currentUserId: string | undefined,
    @Body() dto: SetWalletPinDto,
    @Headers('x-user-id') headerUserId?: string,
    @Query('userId') queryUserId?: string,
  ) {
    const userId = currentUserId || headerUserId || dto.userId || queryUserId || 'system-user-id';
    const data = await this.walletService.setWalletPin(userId, dto);
    return { data };
  }

  @Post('pin/verify')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Verify user wallet PIN before payment or withdrawal' })
  async verifyWalletPin(
    @CurrentUser('id') currentUserId: string | undefined,
    @Body() dto: VerifyWalletPinDto,
    @Headers('x-user-id') headerUserId?: string,
    @Query('userId') queryUserId?: string,
  ) {
    const userId = currentUserId || headerUserId || dto.userId || queryUserId || 'system-user-id';
    const data = await this.walletService.verifyWalletPin(userId, dto);
    return { data };
  }

  @Patch('pin/settings')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Update wallet PIN requirement settings' })
  async updatePinSettings(
    @CurrentUser('id') currentUserId: string | undefined,
    @Body() dto: UpdateWalletPinSettingsDto,
    @Headers('x-user-id') headerUserId?: string,
    @Query('userId') queryUserId?: string,
  ) {
    const userId = currentUserId || headerUserId || dto.userId || queryUserId || 'system-user-id';
    const data = await this.walletService.updatePinSettings(userId, dto);
    return { data };
  }

}
