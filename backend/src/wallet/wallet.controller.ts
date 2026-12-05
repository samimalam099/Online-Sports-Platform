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
  Req,
  RawBodyRequest,
  UseGuards,
  ServiceUnavailableException,
  UnauthorizedException,
} from '@nestjs/common';
import type { Request } from 'express';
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
} from './dto/wallet.dto';

@ApiTags('Wallet')
@Controller('wallet')
export class WalletController {
  constructor(private readonly walletService: WalletService) {}

  private requireAuthenticatedUserId(userId?: string | null): string {
    if (!userId) {
      throw new UnauthorizedException('Authentication required');
    }
    return userId;
  }

  @Get()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get current user wallet balance, stats, and recent transactions' })
  async getWallet(
    @CurrentUser('id') currentUserId?: string,
  ) {
    const userId = this.requireAuthenticatedUserId(currentUserId);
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
  async getTransactions(
    @CurrentUser('id') currentUserId: string | undefined,
    @Query('category') category?: string,
    @Query('type') type?: string,
    @Query('page') page?: string,
    @Query('limit') limit?: string,
  ) {
    const userId = this.requireAuthenticatedUserId(currentUserId);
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
    @Body() dto: InitiateTopupDto,
  ) {
    const userId = this.requireAuthenticatedUserId(currentUserId);
    return await this.walletService.initiateTopup(userId, dto);
  }

  @Post('topup/verify')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Verify payment gateway signature & credit wallet' })
  async verifyTopup(
    @CurrentUser('id') currentUserId: string | undefined,
    @Body() dto: VerifyTopupDto,
  ) {
    const userId = this.requireAuthenticatedUserId(currentUserId);
    return await this.walletService.verifyTopup(userId, dto);
  }

  @Post('razorpay/webhook')
  @ApiOperation({ summary: 'Receive signed Razorpay payment and payout status events' })
  async razorpayWebhook(
    @Headers('x-razorpay-signature') signature: string | undefined,
    @Req() request: RawBodyRequest<Request>,
  ) {
    if (!request.rawBody) {
      throw new ServiceUnavailableException('Webhook request body is unavailable');
    }
    return this.walletService.processRazorpayWebhook(request.rawBody, signature);
  }

  @Post('pay')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Pay directly from wallet for ground booking, tournament, or coaching' })
  async payFromWallet(
    @CurrentUser('id') currentUserId: string | undefined,
    @Body() dto: PayFromWalletDto,
  ) {
    const userId = this.requireAuthenticatedUserId(currentUserId);
    return await this.walletService.payFromWallet(userId, dto);
  }

  @Post('withdraw')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Submit a withdrawal request to bank account or UPI' })
  async requestWithdrawal(
    @CurrentUser('id') currentUserId: string | undefined,
    @Body() dto: CreateWithdrawalDto,
  ) {
    const userId = this.requireAuthenticatedUserId(currentUserId);
    return await this.walletService.requestWithdrawal(userId, dto);
  }

  @Get('withdrawals')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get user withdrawal requests and status history' })
  async getWithdrawals(@CurrentUser('id') currentUserId?: string) {
    const userId = this.requireAuthenticatedUserId(currentUserId);
    return await this.walletService.getWithdrawals(userId);
  }

  @Get('bank-accounts')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get saved bank accounts and UPI payout destinations' })
  async getBankAccounts(@CurrentUser('id') currentUserId?: string) {
    const userId = this.requireAuthenticatedUserId(currentUserId);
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
    const userId = this.requireAuthenticatedUserId(currentUserId);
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
    const userId = this.requireAuthenticatedUserId(currentUserId);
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
    const userId = this.requireAuthenticatedUserId(currentUserId);
    return await this.walletService.payEventRegistrationFee(userId, registrationId);
  }

  @Get('pin/status')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get current user wallet PIN configuration status' })
  async getPinStatus(@CurrentUser('id') currentUserId: string | undefined) {
    const userId = this.requireAuthenticatedUserId(currentUserId);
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
  ) {
    const userId = this.requireAuthenticatedUserId(currentUserId);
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
  ) {
    const userId = this.requireAuthenticatedUserId(currentUserId);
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
  ) {
    const userId = this.requireAuthenticatedUserId(currentUserId);
    const data = await this.walletService.updatePinSettings(userId, dto);
    return { data };
  }

}
