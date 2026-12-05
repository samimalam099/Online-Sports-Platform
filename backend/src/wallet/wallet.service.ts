import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ConflictException,
  ServiceUnavailableException,
  ForbiddenException,
  UnauthorizedException,
  Logger,
} from '@nestjs/common';
import * as crypto from 'crypto';
import { promisify } from 'util';
import { PrismaService } from '../prisma/prisma.service';

const scryptAsync = promisify(crypto.scrypt);
import {
  InitiateTopupDto,
  VerifyTopupDto,
  PayFromWalletDto,
  CreateWithdrawalDto,
  CreateBankAccountDto,
  AdminProcessWithdrawalDto,
  AdminWalletAdjustmentDto,
  SetWalletPinDto,
  VerifyWalletPinDto,
  UpdateWalletPinSettingsDto,
} from './dto/wallet.dto';
import {
  TransactionType,
  TransactionStatus,
  WalletTransactionCategory,
  WithdrawalStatus,
  TopupStatus,
  BookingStatus,
  Prisma,
} from '@prisma/client';

type RazorpayCredentials = {
  keyId: string;
  keySecret: string;
};

type RazorpayResponse = Record<string, unknown>;

function asRecord(value: unknown): RazorpayResponse | null {
  return value && typeof value === 'object' && !Array.isArray(value)
    ? (value as RazorpayResponse)
    : null;
}

class RazorpayRequestError extends ServiceUnavailableException {
  constructor(readonly upstreamStatus: number) {
    super(
      upstreamStatus === 401
        ? 'Razorpay authentication failed. Verify the configured key pair and mode.'
        : 'Razorpay could not complete the request. Please try again.',
    );
  }
}

@Injectable()
export class WalletService {
  private readonly logger = new Logger(WalletService.name);

  constructor(private readonly prisma: PrismaService) {}

  private readonly walletCache = new Map<string, { data: any; expiry: number }>();

  private getRazorpayCredentials(prefix: 'RAZORPAY' | 'RAZORPAYX'): RazorpayCredentials {
    const keyId = process.env[`${prefix}_KEY_ID`];
    const keySecret = process.env[`${prefix}_KEY_SECRET`];
    if (!keyId || !keySecret) {
      throw new ServiceUnavailableException(`${prefix} API credentials are not configured`);
    }
    const expectedMode = process.env.NODE_ENV === 'production' ? 'live' : 'test';
    if (!keyId.startsWith(`rzp_${expectedMode}_`)) {
      throw new ServiceUnavailableException(
        `${prefix} must use Razorpay ${expectedMode} credentials in this environment`,
      );
    }
    return { keyId, keySecret };
  }

  private async razorpayRequest(
    path: string,
    credentials: RazorpayCredentials,
    options: {
      method?: 'GET' | 'POST';
      body?: Record<string, unknown>;
      headers?: Record<string, string>;
    } = {},
  ): Promise<RazorpayResponse> {
    let response: Response;
    try {
      response = await fetch(`https://api.razorpay.com/v1${path}`, {
        method: options.method || 'GET',
        headers: {
          Authorization: `Basic ${Buffer.from(`${credentials.keyId}:${credentials.keySecret}`).toString('base64')}`,
          ...(options.body ? { 'Content-Type': 'application/json' } : {}),
          ...options.headers,
        },
        ...(options.body ? { body: JSON.stringify(options.body) } : {}),
        signal: AbortSignal.timeout(15000),
      });
    } catch {
      throw new ServiceUnavailableException(
        'Razorpay could not be reached. Please try again.',
      );
    }

    if (!response.ok) {
      throw new RazorpayRequestError(response.status);
    }

    let payload: unknown;
    try {
      payload = await response.json();
    } catch {
      throw new ServiceUnavailableException('Razorpay returned an invalid response');
    }
    if (!payload || typeof payload !== 'object' || Array.isArray(payload)) {
      throw new ServiceUnavailableException('Razorpay returned an invalid response');
    }
    return payload as RazorpayResponse;
  }

  public clearUserWalletCache(userId?: string) {
    if (userId) {
      this.walletCache.delete(userId);
    } else {
      this.walletCache.clear();
    }
  }

  private async resolveValidUserId(userId?: string): Promise<string> {
    if (!userId) {
      throw new UnauthorizedException('Authentication required: Valid user session not found');
    }
    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!user) {
      throw new UnauthorizedException('Authentication required: Valid user session not found');
    }
    return user.id;
  }

  // 1. Get Wallet Overview
  async getWallet(rawUserId: string) {
    const userId = await this.resolveValidUserId(rawUserId);

    const now = Date.now();
    const cached = this.walletCache.get(userId);
    if (cached && cached.expiry > now) {
      return cached.data;
    }

    let wallet = await this.prisma.wallet.findUnique({
      where: { userId },
      include: {
        transactions: {
          take: 20,
          orderBy: { createdAt: 'desc' },
        },
        withdrawals: {
          take: 5,
          orderBy: { createdAt: 'desc' },
        },
      },
    });

    if (!wallet) {
      wallet = await this.prisma.wallet.create({
        data: {
          userId,
          balance: 0.0,
          lockedAmount: 0.0,
          currency: 'INR',
          totalAdded: 0.0,
          totalSpent: 0.0,
          totalRefunded: 0.0,
          totalWithdrawn: 0.0,
        },
        include: {
          transactions: {
            take: 20,
            orderBy: { createdAt: 'desc' },
          },
          withdrawals: {
            take: 5,
            orderBy: { createdAt: 'desc' },
          },
        },
      });
    }

    // Pending withdrawal amount calculation
    const pendingWithdrawalSum = (wallet.withdrawals || [])
      .filter((w) => w.status === WithdrawalStatus.PENDING || w.status === WithdrawalStatus.PROCESSING)
      .reduce((sum, w) => sum + w.amount, 0);

    const result = {
      id: wallet.id,
      userId: wallet.userId,
      balance: Math.round(wallet.balance * 100) / 100,
      lockedAmount: Math.round(wallet.lockedAmount * 100) / 100,
      availableBalance: Math.max(0, Math.round((wallet.balance) * 100) / 100),
      currency: wallet.currency,
      totalAdded: Math.round(wallet.totalAdded * 100) / 100,
      totalSpent: Math.round(wallet.totalSpent * 100) / 100,
      totalRefunded: Math.round(wallet.totalRefunded * 100) / 100,
      totalWithdrawn: Math.round(wallet.totalWithdrawn * 100) / 100,
      pendingWithdrawalAmount: Math.round(pendingWithdrawalSum * 100) / 100,
      transactions: wallet.transactions,
      recentWithdrawals: wallet.withdrawals,
      isPinEnabled: wallet.isPinEnabled,
      pinSetAt: wallet.pinSetAt,
    };

    this.walletCache.set(userId, { data: result, expiry: now + 3000 });
    return result;
  }

  // 2. Paginated & Filtered Transaction History
  async getTransactionHistory(
    rawUserId: string,
    filter?: {
      category?: string;
      type?: string;
      page?: number;
      limit?: number;
    },
  ) {
    const userId = await this.resolveValidUserId(rawUserId);
    const page = Math.max(1, filter?.page || 1);
    const limit = Math.min(50, Math.max(1, filter?.limit || 20));
    const skip = (page - 1) * limit;

    const where: any = { userId };
    if (filter?.type && ['CREDIT', 'DEBIT'].includes(filter.type.toUpperCase())) {
      where.type = filter.type.toUpperCase() as TransactionType;
    }
    if (filter?.category && Object.values(WalletTransactionCategory).includes(filter.category as any)) {
      where.category = filter.category as WalletTransactionCategory;
    }

    const [total, items] = await Promise.all([
      this.prisma.walletTransaction.count({ where }),
      this.prisma.walletTransaction.findMany({
        where,
        skip,
        take: limit,
        orderBy: { createdAt: 'desc' },
      }),
    ]);

    return {
      total,
      page,
      limit,
      totalPages: Math.ceil(total / limit),
      items,
    };
  }

  // 3. Initiate Top-up (Razorpay / Gateway Order Creation)
  async initiateTopup(rawUserId: string, dto: InitiateTopupDto) {
    const userId = await this.resolveValidUserId(rawUserId);

    if (!dto.amount || dto.amount < 10) {
      throw new BadRequestException('Minimum deposit amount is ₹10');
    }
    if (dto.amount > 100000) {
      throw new BadRequestException('Maximum single deposit amount is ₹1,00,000');
    }
    if (!/^[\da-f]{32}$/i.test(dto.idempotencyKey || '')) {
      throw new BadRequestException('A valid top-up idempotency key is required');
    }
    const amountPaise = Math.round(dto.amount * 100);
    if (!Number.isSafeInteger(amountPaise) || Math.abs(amountPaise - dto.amount * 100) > 1e-6) {
      throw new BadRequestException('Top-up amount must have no more than two decimal places');
    }

    const credentials = this.getRazorpayCredentials('RAZORPAY');
    const existing = await this.prisma.topupOrder.findUnique({
      where: { idempotencyKey: dto.idempotencyKey },
    });
    if (existing) {
      if (
        existing.userId !== userId ||
        existing.amount !== amountPaise / 100 ||
        existing.status !== TopupStatus.PENDING
      ) {
        throw new BadRequestException('Top-up idempotency key has already been used');
      }
      return {
        orderId: existing.orderId,
        amount: existing.amount,
        amountPaise,
        currency: existing.currency,
        keyId: credentials.keyId,
        paymentMethod: existing.paymentMethod,
      };
    }

    let wallet = await this.prisma.wallet.findUnique({ where: { userId } });
    if (!wallet) {
      wallet = await this.prisma.wallet.create({
        data: {
          userId,
          balance: 0.0,
          lockedAmount: 0.0,
          currency: 'INR',
          totalAdded: 0.0,
          totalSpent: 0.0,
          totalRefunded: 0.0,
          totalWithdrawn: 0.0,
        },
      });
    }

    const gatewayOrder = await this.razorpayRequest('/orders', credentials, {
      method: 'POST',
      body: {
        amount: amountPaise,
        currency: 'INR',
        receipt: dto.idempotencyKey.slice(0, 40),
        notes: { user_id: userId },
      },
    });
    const orderId = gatewayOrder.id;
    if (
      typeof orderId !== 'string' ||
      !orderId.startsWith('order_') ||
      gatewayOrder.amount !== amountPaise ||
      gatewayOrder.currency !== 'INR'
    ) {
      throw new ServiceUnavailableException('Razorpay returned an invalid order');
    }

    const order = await this.prisma.topupOrder.create({
      data: {
        userId,
        walletId: wallet.id,
        orderId,
        amount: amountPaise / 100,
        currency: 'INR',
        paymentMethod: 'RAZORPAY',
        idempotencyKey: dto.idempotencyKey || null,
        status: TopupStatus.PENDING,
      },
    });

    return {
      orderId: order.orderId,
      amount: order.amount,
      amountPaise,
      currency: order.currency,
      keyId: credentials.keyId,
      paymentMethod: order.paymentMethod,
    };
  }

  // 4. Verify Payment & Credit Wallet (Idempotent server-side execution)
  async verifyTopup(rawUserId: string, dto: VerifyTopupDto) {
    const userId = await this.resolveValidUserId(rawUserId);

    const order = await this.prisma.topupOrder.findUnique({
      where: { orderId: dto.orderId },
    });

    if (!order) {
      throw new NotFoundException(`Order ${dto.orderId} not found`);
    }

    if (order.userId !== userId) {
      throw new ForbiddenException('Order does not belong to current user');
    }

    const credentials = this.getRazorpayCredentials('RAZORPAY');

    const expectedSignature = crypto
      .createHmac('sha256', credentials.keySecret)
      .update(`${dto.orderId}|${dto.paymentId}`)
      .digest();
    if (!/^[\da-f]{64}$/i.test(dto.signature)) {
      throw new BadRequestException('Invalid payment signature');
    }
    const providedSignature = Buffer.from(dto.signature, 'hex');
    if (!crypto.timingSafeEqual(expectedSignature, providedSignature)) {
      throw new BadRequestException('Invalid payment signature verification failed');
    }

    let payment = await this.razorpayRequest(
      `/payments/${encodeURIComponent(dto.paymentId)}`,
      credentials,
    );
    if (payment.status === 'authorized') {
      payment = await this.razorpayRequest(
        `/payments/${encodeURIComponent(dto.paymentId)}/capture`,
        credentials,
        {
          method: 'POST',
          body: { amount: Math.round(order.amount * 100), currency: 'INR' },
        },
      );
    }
    if (
      payment.order_id !== order.orderId ||
      payment.amount !== Math.round(order.amount * 100) ||
      payment.currency !== 'INR' ||
      payment.status !== 'captured'
    ) {
      throw new BadRequestException('Razorpay payment does not match this wallet order');
    }

    return this.creditTopup(order, dto.paymentId, dto.signature);
  }

  private async creditTopup(
    order: Prisma.TopupOrderGetPayload<Record<string, never>>,
    paymentId: string,
    signature: string | null,
  ) {
    const result = await this.prisma.$transaction(async (tx) => {
      const claimed = await tx.topupOrder.updateMany({
        where: { id: order.id, status: TopupStatus.PENDING },
        data: { status: TopupStatus.SUCCESS, paymentId, signature },
      });

      if (claimed.count === 0) {
        const existing = await tx.topupOrder.findUnique({ where: { id: order.id } });
        if (existing?.status !== TopupStatus.SUCCESS || existing.paymentId !== paymentId) {
          throw new BadRequestException('Wallet order is no longer available for payment');
        }
        const wallet = await tx.wallet.findUnique({ where: { id: order.walletId } });
        return { wallet, transactionId: paymentId };
      }

      const updatedWallet = await tx.wallet.update({
        where: { id: order.walletId },
        data: {
          balance: { increment: order.amount },
          totalAdded: { increment: order.amount },
        },
      });

      const txn = await tx.walletTransaction.create({
        data: {
          walletId: order.walletId,
          userId: order.userId,
          type: TransactionType.CREDIT,
          category: WalletTransactionCategory.ADD_FUNDS,
          amount: order.amount,
          amountPaise: Math.round(order.amount * 100),
          balanceAfter: updatedWallet.balance,
          description: `Added ₹${order.amount.toFixed(2)} to wallet via Razorpay`,
          referenceId: paymentId,
          referenceType: 'TOPUP_ORDER',
          status: TransactionStatus.SUCCESS,
          metadata: JSON.stringify({ orderId: order.orderId, paymentId }),
        },
      });

      return { wallet: updatedWallet, transactionId: txn.id };
    });

    this.clearUserWalletCache(order.userId);

    return {
      message: `Top-up successful! ₹${order.amount.toFixed(2)} added to wallet.`,
      transactionId: result.transactionId,
      amountAdded: order.amount,
      newBalance: result.wallet?.balance ?? 0,
    };
  }

  async processRazorpayWebhook(rawBody: Buffer, signature?: string) {
    let event: RazorpayResponse | null;
    try {
      event = asRecord(JSON.parse(rawBody.toString('utf8')));
    } catch {
      throw new BadRequestException('Invalid Razorpay webhook payload');
    }
    if (!event || typeof event.event !== 'string') {
      throw new BadRequestException('Invalid Razorpay webhook payload');
    }

    const isPayoutEvent = event.event.startsWith('payout.');
    const secret = process.env[
      isPayoutEvent ? 'RAZORPAYX_WEBHOOK_SECRET' : 'RAZORPAY_WEBHOOK_SECRET'
    ];
    if (!secret) {
      throw new ServiceUnavailableException('Razorpay webhook secret is not configured');
    }
    if (!signature || !/^[\da-f]{64}$/i.test(signature)) {
      throw new UnauthorizedException('Invalid Razorpay webhook signature');
    }
    const expected = crypto.createHmac('sha256', secret).update(rawBody).digest();
    if (!crypto.timingSafeEqual(expected, Buffer.from(signature, 'hex'))) {
      throw new UnauthorizedException('Invalid Razorpay webhook signature');
    }

    const payload = asRecord(event.payload);
    if (event.event === 'payment.captured') {
      const payment = asRecord(asRecord(payload?.payment)?.entity);
      if (
        typeof payment?.id !== 'string' ||
        typeof payment.order_id !== 'string' ||
        typeof payment.amount !== 'number' ||
        payment.currency !== 'INR' ||
        payment.status !== 'captured'
      ) {
        throw new BadRequestException('Invalid captured-payment webhook data');
      }

      const order = await this.prisma.topupOrder.findUnique({
        where: { orderId: payment.order_id },
      });
      if (!order) {
        const mktOrder = await this.prisma.order.findFirst({
          where: { gatewayOrderId: payment.order_id },
        });
        if (!mktOrder) {
          this.logger.warn(`Ignoring captured payment for unknown order ${payment.order_id}`);
          return { received: true };
        }
        const expectedPaise = Math.max(
          0,
          Math.round((mktOrder.totalAmount - (mktOrder.walletAmountApplied || 0)) * 100),
        );
        if (payment.amount !== expectedPaise) {
          throw new BadRequestException('Captured payment amount does not match the marketplace order');
        }
        if (mktOrder.paymentStatus === 'PAID') {
          return { received: true, orderId: mktOrder.id, alreadyPaid: true };
        }
        await this.prisma.order.updateMany({
          where: { id: mktOrder.id, paymentStatus: 'PENDING' },
          data: {
            paymentStatus: 'PAID',
            status: mktOrder.status === 'PENDING' ? 'CONFIRMED' : mktOrder.status,
            gatewayPaymentId: payment.id,
            paymentId: mktOrder.paymentId ?? payment.id,
          },
        });
        return { received: true, orderId: mktOrder.id, paymentStatus: 'PAID' };
      }
      if (payment.amount !== Math.round(order.amount * 100)) {
        throw new BadRequestException('Captured payment amount does not match the wallet order');
      }
      return this.creditTopup(order, payment.id, null);
    }

    if (isPayoutEvent) {
      const payout = asRecord(asRecord(payload?.payout)?.entity);
      if (
        typeof payout?.status !== 'string' ||
        (typeof payout.reference_id !== 'string' && typeof payout.id !== 'string')
      ) {
        throw new BadRequestException('Invalid payout webhook data');
      }
      const statusDetails = asRecord(payout.status_details);
      return this.applyPayoutStatus(
        typeof payout.reference_id === 'string' ? payout.reference_id : null,
        typeof payout.id === 'string' ? payout.id : null,
        payout.status,
        typeof payout.utr === 'string' ? payout.utr : null,
        typeof statusDetails?.description === 'string' ? statusDetails.description : null,
      );
    }

    if (event.event === 'refund.processed' || event.event === 'refund.failed') {
      const refund = asRecord(asRecord(payload?.refund)?.entity);
      if (typeof refund?.payment_id !== 'string' || typeof refund.amount !== 'number') {
        throw new BadRequestException('Invalid refund webhook data');
      }
      const nextRefundStatus =
        event.event === 'refund.processed' ? 'REFUNDED' : 'GATEWAY_REFUND_FAILED';
      const updated = await this.prisma.order.updateMany({
        where: {
          OR: [
            { gatewayPaymentId: refund.payment_id },
            { paymentId: refund.payment_id },
          ],
          refundStatus: 'GATEWAY_REFUND_PENDING',
        },
        data: {
          refundStatus: nextRefundStatus,
          ...(typeof refund.id === 'string' ? { gatewayRefundId: refund.id } : {}),
        },
      });
      return {
        received: true,
        reconciledOrders: updated.count,
        refundStatus: nextRefundStatus,
      };
    }

    return { received: true };
  }

  async createGatewayOrder(params: {
    amountPaise: number;
    receipt: string;
    notes?: Record<string, string>;
  }): Promise<{ orderId: string; amountPaise: number; currency: string; keyId: string }> {
    const amountPaise = Math.round(params.amountPaise);
    if (!Number.isSafeInteger(amountPaise) || amountPaise <= 0) {
      throw new BadRequestException('Gateway order amount must be greater than zero');
    }
    const credentials = this.getRazorpayCredentials('RAZORPAY');
    const gatewayOrder = await this.razorpayRequest('/orders', credentials, {
      method: 'POST',
      body: {
        amount: amountPaise,
        currency: 'INR',
        receipt: params.receipt.slice(0, 40),
        ...(params.notes ? { notes: params.notes } : {}),
      },
    });
    const orderId = gatewayOrder.id;
    if (
      typeof orderId !== 'string' ||
      !orderId.startsWith('order_') ||
      gatewayOrder.amount !== amountPaise ||
      gatewayOrder.currency !== 'INR'
    ) {
      throw new ServiceUnavailableException('Razorpay returned an invalid order');
    }
    return {
      orderId,
      amountPaise,
      currency: 'INR',
      keyId: credentials.keyId,
    };
  }

  async verifyAndCaptureGatewayPayment(params: {
    orderId: string;
    paymentId: string;
    signature: string;
    expectedAmountPaise: number;
  }): Promise<{ paymentId: string; status: string; amountPaise: number }> {
    const credentials = this.getRazorpayCredentials('RAZORPAY');
    const expectedSignature = crypto
      .createHmac('sha256', credentials.keySecret)
      .update(`${params.orderId}|${params.paymentId}`)
      .digest();
    if (!/^[\da-f]{64}$/i.test(params.signature || '')) {
      throw new BadRequestException('Invalid payment signature');
    }
    const providedSignature = Buffer.from(params.signature, 'hex');
    if (
      expectedSignature.length !== providedSignature.length ||
      !crypto.timingSafeEqual(expectedSignature, providedSignature)
    ) {
      throw new BadRequestException('Invalid payment signature verification failed');
    }

    const expectedAmountPaise = Math.round(params.expectedAmountPaise);
    let payment = await this.razorpayRequest(
      `/payments/${encodeURIComponent(params.paymentId)}`,
      credentials,
    );
    if (payment.status === 'authorized') {
      payment = await this.razorpayRequest(
        `/payments/${encodeURIComponent(params.paymentId)}/capture`,
        credentials,
        {
          method: 'POST',
          body: { amount: expectedAmountPaise, currency: 'INR' },
        },
      );
    }
    if (
      payment.order_id !== params.orderId ||
      payment.amount !== expectedAmountPaise ||
      payment.currency !== 'INR' ||
      payment.status !== 'captured'
    ) {
      throw new BadRequestException('Razorpay payment does not match this order');
    }
    return {
      paymentId: params.paymentId,
      status: 'captured',
      amountPaise: expectedAmountPaise,
    };
  }

  async initiateGatewayRefund(params: {
    paymentId: string;
    amountPaise: number;
    notes?: Record<string, string>;
  }): Promise<{ refundId: string; status: string }> {
    const amountPaise = Math.round(params.amountPaise);
    if (!params.paymentId || !Number.isSafeInteger(amountPaise) || amountPaise <= 0) {
      throw new BadRequestException('Invalid gateway refund parameters');
    }
    const credentials = this.getRazorpayCredentials('RAZORPAY');
    const refund = await this.razorpayRequest(
      `/payments/${encodeURIComponent(params.paymentId)}/refund`,
      credentials,
      {
        method: 'POST',
        body: {
          amount: amountPaise,
          ...(params.notes ? { notes: params.notes } : {}),
        },
      },
    );
    const refundId = typeof refund.id === 'string' ? refund.id : '';
    const status = typeof refund.status === 'string' ? refund.status : 'pending';
    return { refundId, status };
  }

  async creditMarketplaceSellerEarnings(
    tx: Prisma.TransactionClient,
    params: {
      sellerId: string;
      orderId: string;
      orderNumber: string;
      amountPaise: number;
      description: string;
    },
  ) {
    const grossPaise = Math.round(params.amountPaise);
    if (!params.sellerId || grossPaise <= 0) return null;

    const idempotencyKey = `mkt_seller_earn_${params.orderId}_${params.sellerId}`;
    const existing = await tx.walletTransaction.findFirst({
      where: { userId: params.sellerId, idempotencyKey },
    });
    if (existing) return existing;

    const sellerUser = await tx.user.findUnique({
      where: { id: params.sellerId },
      select: { id: true },
    });
    if (!sellerUser) {
      this.logger.warn(`Skipping seller settlement: seller user ${params.sellerId} not found`);
      return null;
    }

    let wallet = await tx.wallet.findUnique({ where: { userId: params.sellerId } });
    if (!wallet) {
      wallet = await tx.wallet.create({
        data: { userId: params.sellerId, balance: 0, currency: 'INR' },
      });
    }

    const liabilityPaise = wallet.refundLiabilityPaise ?? 0;
    const offsetPaise = Math.min(liabilityPaise, grossPaise);
    const netCreditPaise = grossPaise - offsetPaise;
    const netCreditRupees = netCreditPaise / 100;
    const grossRupees = grossPaise / 100;

    const updatedWallet = await tx.wallet.update({
      where: { id: wallet.id },
      data: {
        ...(netCreditRupees > 0 ? { balance: { increment: netCreditRupees } } : {}),
        ...(offsetPaise > 0 ? { refundLiabilityPaise: { decrement: offsetPaise } } : {}),
        totalAdded: { increment: grossRupees },
      },
    });

    return await tx.walletTransaction.create({
      data: {
        walletId: wallet.id,
        userId: params.sellerId,
        type: TransactionType.CREDIT,
        category: WalletTransactionCategory.BOOKING_PAYMENT,
        amount: grossRupees,
        amountPaise: grossPaise,
        balanceAfter: updatedWallet.balance,
        description:
          offsetPaise > 0
            ? `${params.description} (₹${(offsetPaise / 100).toFixed(2)} applied to refund liability)`
            : params.description,
        referenceType: 'MARKETPLACE_SETTLEMENT',
        referenceId: params.orderId,
        idempotencyKey,
        status: TransactionStatus.SUCCESS,
      },
    });
  }

  // 5. Pay Directly from Wallet (Server-authoritative amount, ownership, PIN, mandatory idempotency)
  async payFromWallet(rawUserId: string, dto: PayFromWalletDto) {
    const userId = await this.resolveValidUserId(rawUserId);
    const idempotencyKey = dto.idempotencyKey?.trim();
    if (!idempotencyKey || idempotencyKey.length < 8) {
      throw new BadRequestException(
        'A valid idempotencyKey (minimum 8 characters) is required for wallet payments',
      );
    }

    let result: {
      message: string;
      transactionId: string;
      amount: number;
      remainingBalance: number;
      referenceId: string | null;
      referenceType?: string | null;
      idempotent?: boolean;
    };

    try {
      result = await this.prisma.$transaction(async (tx) => {
      // 1. Idempotency check inside transaction
      const existing = await tx.walletTransaction.findFirst({
        where: { userId, idempotencyKey },
      });
      if (existing) {
        if (
          existing.referenceId !== dto.referenceId ||
          existing.referenceType !== dto.referenceType
        ) {
          throw new ConflictException(
            'Idempotency key already used for a different payment reference',
          );
        }
        return {
          message: 'Payment already completed (idempotent)',
          transactionId: existing.id,
          amount: existing.amount,
          remainingBalance: existing.balanceAfter ?? 0,
          referenceId: existing.referenceId,
          referenceType: existing.referenceType,
          idempotent: true,
        };
      }

      // 2. Resolve authoritative reference, verify ownership & status, compute server price
      let amountPaise = 0;
      let category: WalletTransactionCategory =
        WalletTransactionCategory.BOOKING_PAYMENT;
      let targetKind:
        | 'TOURNAMENT_REGISTRATION'
        | 'GROUND_RESERVATION'
        | 'GROUND_BOOKING'
        | 'MARKETPLACE_ORDER' = 'GROUND_BOOKING';

      if (dto.referenceType === 'TOURNAMENT_REGISTRATION') {
        category = WalletTransactionCategory.TOURNAMENT_PAYMENT;
        targetKind = 'TOURNAMENT_REGISTRATION';
        const reg = await tx.tournamentRegistration.findUnique({
          where: { id: dto.referenceId },
          include: { tournament: true, team: true },
        });
        if (!reg) {
          throw new NotFoundException(
            `Tournament registration '${dto.referenceId}' not found`,
          );
        }
        if (!reg.team || reg.team.organizerId !== userId) {
          throw new ForbiddenException(
            'You are not authorized to pay for this tournament registration',
          );
        }
        if (!reg.tournament) {
          throw new NotFoundException('Associated tournament not found');
        }
        const tStatus = String(reg.tournament.status || '');
        if (tStatus === 'CANCELLED' || tStatus === 'COMPLETED') {
          throw new BadRequestException(
            'Tournament is no longer accepting registration payments',
          );
        }
        if (reg.status === 'REJECTED' || (reg.status as string) === 'CANCELLED') {
          throw new BadRequestException(
            'Cannot pay for a cancelled or rejected registration',
          );
        }
        if (
          reg.tournament.registrationEnd &&
          reg.tournament.registrationEnd < new Date()
        ) {
          throw new BadRequestException(
            'Tournament registration deadline has expired',
          );
        }
        if (reg.paymentStatus === 'PAID') {
          throw new BadRequestException(
            'Tournament registration is already paid',
          );
        }
        const fee =
          reg.paymentAmount > 0
            ? reg.paymentAmount
            : reg.tournament.entryFee ?? 0;
        amountPaise = Math.round(fee * 100);
      } else if (
        dto.referenceType === 'GROUND_BOOKING' ||
        dto.referenceType === 'GROUND_RESERVATION'
      ) {
        const reservation = await tx.groundBookingReservation.findUnique({
          where: { id: dto.referenceId },
        });
        if (reservation) {
          targetKind = 'GROUND_RESERVATION';
          if (reservation.userId !== userId) {
            throw new ForbiddenException(
              'You are not authorized to pay for this reservation',
            );
          }
          if (
            reservation.status === 'PAID_PENDING_CONFIRMATION' ||
            reservation.status === 'CONSUMED' ||
            reservation.status === 'CONFIRMED'
          ) {
            throw new BadRequestException(
              'Reservation is already paid',
            );
          }
          if (reservation.status !== 'HELD') {
            throw new BadRequestException('Reservation is no longer active');
          }
          if (reservation.expiresAt <= new Date()) {
            throw new BadRequestException(
              'Reservation has expired. Please select your slots again.',
            );
          }
          amountPaise = reservation.totalAmountPaise;
        } else {
          targetKind = 'GROUND_BOOKING';
          const booking = await tx.booking.findUnique({
            where: { id: dto.referenceId },
          });
          if (!booking) {
            throw new NotFoundException(
              `Ground booking or reservation '${dto.referenceId}' not found`,
            );
          }
          if (booking.userId !== userId) {
            throw new ForbiddenException(
              'You are not authorized to pay for this booking',
            );
          }
          if (
            booking.status === BookingStatus.CONFIRMED ||
            booking.status === BookingStatus.COMPLETED
          ) {
            throw new BadRequestException('Booking is already paid');
          }
          if (booking.status === BookingStatus.CANCELLED) {
            throw new BadRequestException('Cannot pay for a cancelled booking');
          }
          amountPaise =
            booking.groundBaseAmountPaise ?? Math.round(booking.amount * 100);
        }
      } else if (dto.referenceType === 'MARKETPLACE_ORDER') {
        targetKind = 'MARKETPLACE_ORDER';
        const order = await tx.order.findUnique({
          where: { id: dto.referenceId },
        });
        if (!order) {
          throw new NotFoundException(`Order '${dto.referenceId}' not found`);
        }
        if (order.userId !== userId) {
          throw new ForbiddenException(
            'You are not authorized to pay for this order',
          );
        }
        if (order.paymentStatus === 'PAID') {
          throw new BadRequestException('Order is already paid');
        }
        if (order.status === 'CANCELLED') {
          throw new BadRequestException('Cannot pay for a cancelled order');
        }
        amountPaise = Math.round(order.totalAmount * 100);
      } else {
        throw new BadRequestException(
          `Unsupported wallet payment referenceType: ${dto.referenceType}`,
        );
      }

      if (!Number.isSafeInteger(amountPaise) || amountPaise <= 0) {
        throw new BadRequestException(
          'Calculated payable amount must be greater than zero',
        );
      }

      if (dto.amount !== undefined && dto.amount !== null) {
        const clientPaise = Math.round(dto.amount * 100);
        if (Math.abs(clientPaise - amountPaise) > 1) {
          throw new BadRequestException(
            'Payment amount mismatch with server-calculated payable amount',
          );
        }
      }

      const amountRupees = amountPaise / 100;

      // 3. Fetch wallet & enforce PIN if enabled
      const wallet = await tx.wallet.findUnique({
        where: { userId },
      });

      if (!wallet) {
        throw new NotFoundException('Wallet not found');
      }

      if (wallet.isPinEnabled && wallet.pinHash) {
        if (!dto.pin) {
          throw new BadRequestException(
            'Wallet PIN is required to complete this payment.',
          );
        }
        await this.assertAndVerifyWalletPin(
          wallet,
          userId,
          dto.pin,
          'Invalid Wallet PIN. Payment rejected.',
        );
      }

      const walletBalancePaise = Math.round(wallet.balance * 100);
      if (walletBalancePaise < amountPaise) {
        const shortfall = (amountPaise - walletBalancePaise) / 100;
        throw new BadRequestException(
          `Insufficient wallet balance (₹${wallet.balance.toFixed(2)}). Total payable is ₹${amountRupees.toFixed(2)}. Shortfall: ₹${shortfall.toFixed(2)}. Please add money.`,
        );
      }

      // 4. Atomic conditional balance deduction
      const deducted = await tx.wallet.updateMany({
        where: { id: wallet.id, balance: { gte: amountRupees } },
        data: {
          balance: { decrement: amountRupees },
          totalSpent: { increment: amountRupees },
        },
      });
      if (deducted.count !== 1) {
        throw new BadRequestException(
          'Concurrent transaction conflict: Insufficient wallet balance.',
        );
      }
      const updatedWallet = await tx.wallet.findUniqueOrThrow({
        where: { id: wallet.id },
      });

      // 5. Create immutable ledger record
      const txn = await tx.walletTransaction.create({
        data: {
          walletId: wallet.id,
          userId,
          type: TransactionType.DEBIT,
          category,
          amount: amountRupees,
          amountPaise,
          balanceAfter: updatedWallet.balance,
          description:
            dto.description ||
            `Payment for ${dto.referenceType} (${dto.referenceId})`,
          referenceId: dto.referenceId,
          referenceType: dto.referenceType,
          idempotencyKey,
          status: TransactionStatus.SUCCESS,
        },
      });

      // 6. Atomically claim and update underlying target record (prevents duplicate settlement across different keys!)
      if (targetKind === 'TOURNAMENT_REGISTRATION') {
        const claimed = await tx.tournamentRegistration.updateMany({
          where: { id: dto.referenceId, paymentStatus: { not: 'PAID' } },
          data: {
            paymentStatus: 'PAID',
            transactionId: txn.id,
          },
        });
        if (claimed.count !== 1) {
          throw new ConflictException('Tournament registration has already been paid');
        }
      } else if (targetKind === 'GROUND_RESERVATION') {
        const claimed = await tx.groundBookingReservation.updateMany({
          where: {
            id: dto.referenceId,
            userId,
            status: 'HELD',
            expiresAt: { gt: new Date() },
          },
          data: { status: 'PAID_PENDING_CONFIRMATION' },
        });
        if (claimed.count !== 1) {
          throw new ConflictException(
            'Ground reservation expired or was already paid concurrently',
          );
        }
      } else if (targetKind === 'GROUND_BOOKING') {
        const claimed = await tx.booking.updateMany({
          where: {
            id: dto.referenceId,
            userId,
            status: BookingStatus.PENDING,
          },
          data: { status: BookingStatus.CONFIRMED },
        });
        if (claimed.count !== 1) {
          throw new ConflictException('Booking has already been paid or cancelled');
        }
      } else if (targetKind === 'MARKETPLACE_ORDER') {
        const claimed = await tx.order.updateMany({
          where: {
            id: dto.referenceId,
            userId,
            paymentStatus: { not: 'PAID' },
            status: { not: 'CANCELLED' },
          },
          data: {
            paymentStatus: 'PAID',
            status: 'CONFIRMED',
            paymentId: txn.id,
          },
        });
        if (claimed.count !== 1) {
          throw new ConflictException('Order has already been paid or cancelled');
        }
      }

      return {
        message: 'Payment completed successfully from Playxera Wallet',
        transactionId: txn.id,
        amount: amountRupees,
        remainingBalance: updatedWallet.balance,
        referenceId: dto.referenceId,
        referenceType: dto.referenceType,
      };
    });
    } catch (err: any) {
      if (err?.code === 'P2002') {
        const existing = await this.prisma.walletTransaction.findFirst({
          where: { userId, idempotencyKey },
        });
        if (existing) {
          if (
            existing.referenceId !== dto.referenceId ||
            existing.referenceType !== dto.referenceType
          ) {
            throw new ConflictException(
              'Idempotency key already used for a different payment reference',
            );
          }
          return {
            message: 'Payment already completed (idempotent)',
            transactionId: existing.id,
            amount: existing.amount,
            remainingBalance: existing.balanceAfter ?? 0,
            referenceId: existing.referenceId,
            referenceType: existing.referenceType,
            idempotent: true,
          };
        }
      }
      throw err;
    }

    this.clearUserWalletCache(userId);

    // Non-fatal notification after transaction commits
    if (!('idempotent' in result && result.idempotent)) {
      this.prisma.notification
        .create({
          data: {
            userId,
            title: 'Payment Successful! 💳',
            message: `Paid ₹${result.amount.toFixed(2)} for ${dto.referenceType}. Transaction ID: ${result.transactionId}. New balance: ₹${result.remainingBalance.toFixed(2)}.`,
            type: 'PAYMENT',
          },
        })
        .catch((err) =>
          this.logger.warn(`Failed to create payment notification: ${err?.message}`),
        );
    }

    return result;
  }

  async payEventRegistrationFee(
    rawUserId: string,
    registrationId: string,
    pin?: string,
    idempotencyKey?: string,
  ) {
    const userId = await this.resolveValidUserId(rawUserId);
    const reg = await this.prisma.tournamentRegistration.findUnique({
      where: { id: registrationId },
      include: { tournament: true, team: true },
    });
    if (!reg) {
      throw new NotFoundException(
        `Tournament registration '${registrationId}' not found`,
      );
    }
    if (reg.team && reg.team.organizerId !== userId) {
      throw new ForbiddenException(
        'You are not authorized to pay for this tournament registration',
      );
    }
    if (reg.paymentStatus === 'PAID') {
      throw new BadRequestException('Tournament registration is already paid');
    }

    const feeAmount =
      reg.paymentAmount > 0
        ? reg.paymentAmount
        : reg.tournament?.entryFee || 0;

    if (feeAmount <= 0) {
      const updated = await this.prisma.tournamentRegistration.update({
        where: { id: registrationId },
        data: { paymentStatus: 'PAID' },
      });
      return {
        message: 'Free tournament registration confirmed',
        amount: 0,
        referenceId: updated.id,
      };
    }

    return await this.payFromWallet(userId, {
      amount: feeAmount,
      referenceId: registrationId,
      referenceType: 'TOURNAMENT_REGISTRATION',
      description: `Tournament entry fee payment: ${reg.tournament?.name || 'Tournament'}`,
      pin,
      idempotencyKey: idempotencyKey || `tourn_reg_${registrationId}`,
    });
  }

  // 6. Request Withdrawal
  async requestWithdrawal(rawUserId: string, dto: CreateWithdrawalDto) {
    const userId = await this.resolveValidUserId(rawUserId);
    if (dto.amount < 100) {
      throw new BadRequestException('Minimum withdrawal amount is ₹100');
    }
    if (dto.amount > 50000) {
      throw new BadRequestException('Maximum single withdrawal amount is ₹50,000');
    }
    const amountPaise = Math.round(dto.amount * 100);
    if (!Number.isSafeInteger(amountPaise) || Math.abs(amountPaise - dto.amount * 100) > 1e-6) {
      throw new BadRequestException('Withdrawal amount must have no more than two decimal places');
    }

    const currentWallet = await this.prisma.wallet.findUnique({ where: { userId } });
    if (!currentWallet) {
      throw new NotFoundException('Wallet not found');
    }
    if ((currentWallet.refundLiabilityPaise ?? 0) > 0) {
      const liabilityRupees = ((currentWallet.refundLiabilityPaise ?? 0) / 100).toFixed(2);
      throw new BadRequestException(
        `Withdrawal blocked: You have an outstanding refund liability of ₹${liabilityRupees}. Future earnings will settle this balance automatically.`,
      );
    }
    if (currentWallet.balance < dto.amount) {
      throw new BadRequestException(
        `Withdrawal amount (₹${dto.amount}) exceeds your available balance (₹${currentWallet.balance.toFixed(2)})`,
      );
    }
    if (currentWallet.pinHash && currentWallet.isPinEnabled) {
      if (!dto.pin) {
        throw new BadRequestException('Security PIN is required to process withdrawal.');
      }
      await this.assertAndVerifyWalletPin(
        currentWallet,
        userId,
        dto.pin,
        'Invalid Security PIN. Withdrawal rejected.',
      );
    }

    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { name: true, email: true, mobile: true },
    });
    if (!user || user.name.trim().length < 3) {
      throw new BadRequestException('Complete your profile name before requesting a withdrawal');
    }

    const savedBank = dto.bankAccountId
      ? await this.prisma.bankAccount.findFirst({
          where: { id: dto.bankAccountId, userId },
        })
      : null;
    if (dto.bankAccountId && !savedBank) {
      throw new BadRequestException('The selected payout account does not belong to this user');
    }

    const upiId = dto.upiId?.trim() || null;
    const holder = (savedBank?.accountHolderName || dto.accountHolderName || user.name).trim();
    const accountNumber = (savedBank?.accountNumber || dto.accountNumber || '').trim();
    const ifscCode = (savedBank?.ifscCode || dto.ifscCode || '').trim().toUpperCase();
    const bankName = (savedBank?.bankName || dto.bankName || '').trim();
    if (!upiId && (!holder || !accountNumber || !ifscCode || !bankName)) {
      throw new BadRequestException('Provide a saved bank account or complete bank account details');
    }

    const credentials = this.getRazorpayCredentials('RAZORPAYX');
    const payoutAccountNumber = process.env.RAZORPAYX_ACCOUNT_NUMBER;
    if (!payoutAccountNumber) {
      throw new ServiceUnavailableException('RAZORPAYX_ACCOUNT_NUMBER is not configured');
    }

    let contact: RazorpayResponse;
    let fundAccount: RazorpayResponse;
    try {
      contact = await this.razorpayRequest('/contacts', credentials, {
        method: 'POST',
        body: {
          name: user.name.trim(),
          email: user.email,
          ...(user.mobile ? { contact: user.mobile } : {}),
          type: 'customer',
          reference_id: userId,
        },
      });
      if (typeof contact.id !== 'string') {
        throw new ServiceUnavailableException('Razorpay returned an invalid payout contact');
      }

      fundAccount = await this.razorpayRequest('/fund_accounts', credentials, {
        method: 'POST',
        body: upiId
          ? {
              contact_id: contact.id,
              account_type: 'vpa',
              vpa: { address: upiId },
            }
          : {
              contact_id: contact.id,
              account_type: 'bank_account',
              bank_account: {
                name: holder,
                ifsc: ifscCode,
                account_number: accountNumber,
              },
            },
      });
    } catch (error) {
      if (error instanceof RazorpayRequestError) {
        throw new BadRequestException('Razorpay could not validate the withdrawal destination');
      }
      throw error;
    }
    if (typeof fundAccount.id !== 'string' || fundAccount.active === false) {
      throw new BadRequestException('Razorpay rejected the withdrawal destination');
    }

    const withdrawal = await this.prisma.$transaction(async (tx) => {
      const wallet = await tx.wallet.findUnique({
        where: { userId },
      });

      if (!wallet) {
        throw new NotFoundException('Wallet not found');
      }

      if (wallet.balance < dto.amount) {
        throw new BadRequestException(
          `Withdrawal amount (₹${dto.amount}) exceeds your available balance (₹${wallet.balance.toFixed(2)})`,
        );
      }

      const reserved = await tx.wallet.updateMany({
        where: { id: wallet.id, balance: { gte: dto.amount } },
        data: {
          balance: { decrement: dto.amount },
          lockedAmount: { increment: dto.amount },
        },
      });
      if (reserved.count !== 1) {
        throw new BadRequestException('Insufficient available wallet balance');
      }
      const updatedWallet = await tx.wallet.findUniqueOrThrow({
        where: { id: wallet.id },
      });

      const withdrawal = await tx.withdrawalRequest.create({
        data: {
          walletId: wallet.id,
          userId,
          bankAccountId: dto.bankAccountId,
          accountHolderName: holder,
          accountNumber: upiId ? `UPI:${upiId}` : accountNumber,
          ifscCode: upiId ? 'UPI' : ifscCode,
          bankName: upiId ? 'UPI' : bankName,
          upiId,
          amount: dto.amount,
          fee: 0.0,
          netAmount: dto.amount,
          status: WithdrawalStatus.PROCESSING,
        },
      });

      const txn = await tx.walletTransaction.create({
        data: {
          walletId: wallet.id,
          userId,
          type: TransactionType.DEBIT,
          category: WalletTransactionCategory.WITHDRAWAL,
          amount: dto.amount,
          amountPaise,
          balanceAfter: updatedWallet.balance,
          description: upiId
            ? `Withdrawal to UPI (${upiId})`
            : `Withdrawal request to ${bankName} (${accountNumber.slice(-4)})`,
          referenceId: withdrawal.id,
          referenceType: 'WITHDRAWAL',
          status: TransactionStatus.PENDING,
        },
      });

      return {
        withdrawal,
        remainingBalance: updatedWallet.balance,
        transactionId: txn.id,
      };
    });

    let payout: RazorpayResponse | null = null;
    let payoutError: unknown;
    for (let attempt = 0; attempt < 2; attempt += 1) {
      try {
        payout = await this.razorpayRequest('/payouts', credentials, {
        method: 'POST',
        headers: { 'X-Payout-Idempotency': withdrawal.withdrawal.id },
        body: {
          account_number: payoutAccountNumber,
          fund_account_id: fundAccount.id,
          amount: amountPaise,
          currency: 'INR',
          mode: 'IMPS',
          purpose: 'payout',
          queue_if_low_balance: true,
          reference_id: withdrawal.withdrawal.id,
          narration: 'Playxera Wallet',
        },
      });
        break;
      } catch (error) {
        payoutError = error;
        if (error instanceof RazorpayRequestError && error.upstreamStatus < 500) break;
      }
    }

    if (!payout) {
      if (
        payoutError instanceof RazorpayRequestError &&
        payoutError.upstreamStatus < 500
      ) {
        await this.applyPayoutStatus(
          withdrawal.withdrawal.id,
          null,
          'failed',
          null,
          'Razorpay rejected the payout request',
        );
        throw new BadRequestException('Razorpay rejected the payout; reserved funds were restored');
      }
      this.logger.warn(
        `Payout confirmation is pending for withdrawal ${withdrawal.withdrawal.id}`,
      );
      this.clearUserWalletCache(userId);
      return {
        message: 'Withdrawal submitted; payout confirmation is pending',
        withdrawalId: withdrawal.withdrawal.id,
        amount: withdrawal.withdrawal.amount,
        status: WithdrawalStatus.PROCESSING,
        remainingBalance: withdrawal.remainingBalance,
        transactionId: withdrawal.transactionId,
      };
    }

    if (
      typeof payout.id !== 'string' ||
      typeof payout.status !== 'string' ||
      payout.amount !== amountPaise ||
      payout.currency !== 'INR'
    ) {
      this.logger.warn(`Invalid payout response for withdrawal ${withdrawal.withdrawal.id}`);
      this.clearUserWalletCache(userId);
      return {
        message: 'Withdrawal submitted; payout confirmation is pending',
        withdrawalId: withdrawal.withdrawal.id,
        amount: withdrawal.withdrawal.amount,
        status: WithdrawalStatus.PROCESSING,
        remainingBalance: withdrawal.remainingBalance,
        transactionId: withdrawal.transactionId,
      };
    }

    const updatedWithdrawal = await this.applyPayoutStatus(
      withdrawal.withdrawal.id,
      payout.id,
      payout.status,
      typeof payout.utr === 'string' ? payout.utr : null,
      null,
    );
    this.clearUserWalletCache(userId);
    const status = updatedWithdrawal?.status ?? WithdrawalStatus.PROCESSING;
    return {
      message: status === WithdrawalStatus.COMPLETED
        ? 'Withdrawal completed successfully'
        : status === WithdrawalStatus.FAILED || status === WithdrawalStatus.REVERSED
          ? 'Payout failed; reserved funds were restored'
          : 'Withdrawal payout submitted',
      withdrawalId: updatedWithdrawal?.id ?? withdrawal.withdrawal.id,
      amount: withdrawal.withdrawal.amount,
      payoutReference: payout.id,
      status,
      remainingBalance: withdrawal.remainingBalance,
      transactionId: withdrawal.transactionId,
    };
  }

  private async applyPayoutStatus(
    withdrawalId: string | null,
    payoutId: string | null,
    providerStatus: string,
    utr: string | null,
    failureReason: string | null,
  ) {
    const request = await this.prisma.withdrawalRequest.findFirst({
      where: withdrawalId
        ? { id: withdrawalId }
        : payoutId
          ? { payoutReference: payoutId }
          : undefined,
    });
    if (!request) {
      this.logger.warn(`Ignoring payout status for unknown withdrawal ${withdrawalId || payoutId || ''}`);
      return null;
    }

    const finalSuccess = providerStatus === 'processed';
    const finalFailure = ['failed', 'rejected', 'cancelled', 'reversed'].includes(providerStatus);
    const targetStatus = finalSuccess
      ? WithdrawalStatus.COMPLETED
      : providerStatus === 'pending'
        ? WithdrawalStatus.PENDING
        : finalFailure
          ? providerStatus === 'reversed'
            ? WithdrawalStatus.REVERSED
            : WithdrawalStatus.FAILED
          : WithdrawalStatus.PROCESSING;
    const payoutData = {
      ...(payoutId || utr ? { payoutReference: payoutId || utr } : {}),
      ...(failureReason ? { failureReason } : {}),
    };

    if (!finalSuccess && !finalFailure) {
      await this.prisma.withdrawalRequest.updateMany({
        where: {
          id: request.id,
          status: { in: [WithdrawalStatus.PENDING, WithdrawalStatus.PROCESSING] },
        },
        data: { status: targetStatus, ...payoutData },
      });
      this.clearUserWalletCache(request.userId);
      return this.prisma.withdrawalRequest.findUnique({ where: { id: request.id } });
    }

    const updated = await this.prisma.$transaction(async (tx) => {
      const current = await tx.withdrawalRequest.findUnique({ where: { id: request.id } });
      if (!current) return null;

      if (current.status === WithdrawalStatus.COMPLETED) {
        if (providerStatus !== 'reversed') return current;

        await tx.withdrawalRequest.update({
          where: { id: current.id },
          data: {
            status: WithdrawalStatus.REVERSED,
            ...payoutData,
            processedAt: new Date(),
          },
        });
        const wallet = await tx.wallet.update({
          where: { id: current.walletId },
          data: {
            balance: { increment: current.amount },
            totalWithdrawn: { decrement: current.amount },
          },
        });
        await tx.walletTransaction.updateMany({
          where: {
            referenceId: current.id,
            category: WalletTransactionCategory.WITHDRAWAL,
          },
          data: { status: TransactionStatus.FAILED },
        });
        await tx.walletTransaction.create({
          data: {
            walletId: current.walletId,
            userId: current.userId,
            type: TransactionType.CREDIT,
            category: WalletTransactionCategory.WITHDRAWAL_REVERSAL,
            amount: current.amount,
            amountPaise: Math.round(current.amount * 100),
            balanceAfter: wallet.balance,
            description: 'Razorpay reversed the withdrawal; funds restored',
            referenceId: current.id,
            referenceType: 'WITHDRAWAL_REVERSAL',
            status: TransactionStatus.SUCCESS,
          },
        });
        return tx.withdrawalRequest.findUnique({ where: { id: current.id } });
      }

      if (
        current.status !== WithdrawalStatus.PENDING &&
        current.status !== WithdrawalStatus.PROCESSING
      ) {
        return current;
      }

      const changed = await tx.withdrawalRequest.updateMany({
        where: {
          id: current.id,
          status: { in: [WithdrawalStatus.PENDING, WithdrawalStatus.PROCESSING] },
        },
        data: {
          status: targetStatus,
          ...payoutData,
          ...(finalSuccess || finalFailure ? { processedAt: new Date() } : {}),
        },
      });
      if (changed.count !== 1) return tx.withdrawalRequest.findUnique({ where: { id: current.id } });

      if (finalSuccess) {
        await tx.wallet.update({
          where: { id: current.walletId },
          data: {
            lockedAmount: { decrement: current.amount },
            totalWithdrawn: { increment: current.amount },
          },
        });
        await tx.walletTransaction.updateMany({
          where: {
            referenceId: current.id,
            category: WalletTransactionCategory.WITHDRAWAL,
          },
          data: { status: TransactionStatus.SUCCESS },
        });
      } else {
        const wallet = await tx.wallet.update({
          where: { id: current.walletId },
          data: {
            lockedAmount: { decrement: current.amount },
            balance: { increment: current.amount },
          },
        });
        await tx.walletTransaction.updateMany({
          where: {
            referenceId: current.id,
            category: WalletTransactionCategory.WITHDRAWAL,
          },
          data: { status: TransactionStatus.FAILED },
        });
        await tx.walletTransaction.create({
          data: {
            walletId: current.walletId,
            userId: current.userId,
            type: TransactionType.CREDIT,
            category: WalletTransactionCategory.WITHDRAWAL_REVERSAL,
            amount: current.amount,
            amountPaise: Math.round(current.amount * 100),
            balanceAfter: wallet.balance,
            description: failureReason || 'Razorpay failed the withdrawal; funds restored',
            referenceId: current.id,
            referenceType: 'WITHDRAWAL_REVERSAL',
            status: TransactionStatus.SUCCESS,
          },
        });
      }
      return tx.withdrawalRequest.findUnique({ where: { id: current.id } });
    });

    this.clearUserWalletCache(request.userId);
    return updated;
  }

  // 7. Get User Withdrawal Requests
  async getWithdrawals(rawUserId: string) {
    const userId = await this.resolveValidUserId(rawUserId);
    return await this.prisma.withdrawalRequest.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
    });
  }

  // 8. Bank Account Management
  async getBankAccounts(rawUserId: string) {
    const userId = await this.resolveValidUserId(rawUserId);
    return await this.prisma.bankAccount.findMany({
      where: { userId },
      orderBy: { isDefault: 'desc' },
    });
  }

  async createBankAccount(rawUserId: string, dto: CreateBankAccountDto) {
    const userId = await this.resolveValidUserId(rawUserId);

    if (dto.isDefault) {
      await this.prisma.bankAccount.updateMany({
        where: { userId },
        data: { isDefault: false },
      });
    }

    return await this.prisma.bankAccount.create({
      data: {
        userId,
        accountHolderName: dto.accountHolderName,
        accountNumber: dto.accountNumber,
        ifscCode: dto.ifscCode.toUpperCase(),
        bankName: dto.bankName,
        upiId: dto.upiId,
        isDefault: dto.isDefault ?? false,
        isVerified: true,
      },
    });
  }

  async deleteBankAccount(rawUserId: string, accountId: string) {
    const userId = await this.resolveValidUserId(rawUserId);
    const acc = await this.prisma.bankAccount.findFirst({
      where: { id: accountId, userId },
    });
    if (!acc) {
      throw new NotFoundException('Bank account not found');
    }
    await this.prisma.bankAccount.delete({ where: { id: accountId } });
    return { message: 'Bank account removed successfully' };
  }

  // 9. Process Refund Directly to Wallet
  async processRefundToWallet(
    userId: string,
    cancellationRequestId: string,
    amountPaise: number,
    reason: string,
  ) {
    const amountRupees = Math.round((amountPaise / 100) * 100) / 100;
    if (amountRupees <= 0) return null;

    return await this.prisma.$transaction(async (tx) => {
      const idempotencyKey = `refund_${cancellationRequestId}`;
      // Check inside transaction if refund already processed to prevent double refund
      const existing = await tx.walletTransaction.findFirst({
        where: {
          userId,
          OR: [
            { idempotencyKey },
            {
              referenceId: cancellationRequestId,
              category: WalletTransactionCategory.REFUND,
            },
          ],
        },
      });

      if (existing) {
        this.logger.warn(
          `Refund for cancellation ${cancellationRequestId} already credited to wallet`,
        );
        return existing;
      }

      let wallet = await tx.wallet.findUnique({ where: { userId } });
      if (!wallet) {
        wallet = await tx.wallet.create({
          data: { userId, balance: 0, currency: 'INR' },
        });
      }

      const updatedWallet = await tx.wallet.update({
        where: { id: wallet.id },
        data: {
          balance: { increment: amountRupees },
          totalRefunded: { increment: amountRupees },
        },
      });

      const txn = await tx.walletTransaction.create({
        data: {
          walletId: wallet.id,
          userId,
          type: TransactionType.CREDIT,
          category: WalletTransactionCategory.REFUND,
          amount: amountRupees,
          amountPaise,
          balanceAfter: updatedWallet.balance,
          description: `Refund credited for cancellation: ${reason}`,
          referenceId: cancellationRequestId,
          referenceType: 'CANCELLATION_REFUND',
          idempotencyKey,
          status: TransactionStatus.SUCCESS,
        },
      });

      this.clearUserWalletCache(userId);
      return txn;
    });
  }

  // 9b. Credit Partner Booking Earnings (Ground Owner, Academy Owner, Coach, Tournament Organizer)
  async creditPartnerBookingEarnings(data: {
    ownerId: string;
    amount: number;
    bookingId: string;
    bookingType: 'GROUND' | 'ACADEMY' | 'COACH' | 'TOURNAMENT';
    itemName: string;
    customerName?: string;
  }) {
    if (!data.ownerId || data.amount <= 0) return null;

    return await this.prisma.$transaction(async (tx) => {
      const idempotencyKey = `partner_credit_${data.bookingType}_${data.bookingId}`;
      const existing = await tx.walletTransaction.findFirst({
        where: {
          userId: data.ownerId,
          OR: [
            { idempotencyKey },
            {
              referenceId: data.bookingId,
              type: TransactionType.CREDIT,
            },
          ],
        },
      });

      if (existing) {
        return existing;
      }

      let wallet = await tx.wallet.findUnique({ where: { userId: data.ownerId } });
      if (!wallet) {
        wallet = await tx.wallet.create({
          data: {
            userId: data.ownerId,
            balance: 0,
            currency: 'INR',
          },
        });
      }

      const grossPaise = Math.round(data.amount * 100);
      const liabilityPaise = wallet.refundLiabilityPaise ?? 0;
      const offsetPaise = Math.min(liabilityPaise, grossPaise);
      const netCreditPaise = grossPaise - offsetPaise;
      const netCreditRupees = netCreditPaise / 100;

      const updatedWallet = await tx.wallet.update({
        where: { id: wallet.id },
        data: {
          ...(netCreditRupees > 0 ? { balance: { increment: netCreditRupees } } : {}),
          ...(offsetPaise > 0 ? { refundLiabilityPaise: { decrement: offsetPaise } } : {}),
          totalAdded: { increment: data.amount },
        },
      });

      const refType =
        data.bookingType === 'GROUND'
          ? 'GROUND_BOOKING'
          : data.bookingType === 'ACADEMY'
            ? 'ACADEMY_ENROLLMENT'
            : data.bookingType === 'TOURNAMENT'
              ? 'TOURNAMENT_REGISTRATION'
              : 'COACH_BOOKING';

      const txn = await tx.walletTransaction.create({
        data: {
          walletId: wallet.id,
          userId: data.ownerId,
          type: TransactionType.CREDIT,
          category: WalletTransactionCategory.BOOKING_PAYMENT,
          amount: data.amount,
          amountPaise: Math.round(data.amount * 100),
          balanceAfter: updatedWallet.balance,
          description: `Booking Earnings: ${data.itemName}${data.customerName ? ` booked by ${data.customerName}` : ''}`,
          referenceId: data.bookingId,
          referenceType: refType,
          idempotencyKey,
          status: TransactionStatus.SUCCESS,
        },
      });

      this.clearUserWalletCache(data.ownerId);
      return txn;
    });
  }

  // 9c. Debit Partner Cancellation Refund (Adjust partner balance when customer receives refund)
  async debitPartnerCancellationRefund(data: {
    ownerId: string;
    refundAmountRupees: number;
    cancellationId: string;
    itemName: string;
  }) {
    if (!data.ownerId || data.refundAmountRupees <= 0) return null;

    return await this.prisma.$transaction(async (tx) => {
      const idempotencyKey = `partner_refund_debit_${data.cancellationId}`;
      const existing = await tx.walletTransaction.findFirst({
        where: {
          userId: data.ownerId,
          OR: [
            { idempotencyKey },
            {
              referenceId: data.cancellationId,
              type: TransactionType.DEBIT,
              category: WalletTransactionCategory.REFUND,
            },
          ],
        },
      });
      if (existing) return existing;

      const wallet = await tx.wallet.findUnique({ where: { userId: data.ownerId } });
      if (!wallet) return null;

      const refundPaise = Math.round(data.refundAmountRupees * 100);
      const availablePaise = Math.max(0, Math.round(wallet.balance * 100));
      const deductiblePaise = Math.min(availablePaise, refundPaise);
      const deductibleRupees = deductiblePaise / 100;
      const shortfallPaise = refundPaise - deductiblePaise;

      const updatedWallet = await tx.wallet.update({
        where: { id: wallet.id },
        data: {
          ...(deductibleRupees > 0 ? { balance: { decrement: deductibleRupees } } : {}),
          ...(shortfallPaise > 0 ? { refundLiabilityPaise: { increment: shortfallPaise } } : {}),
          totalSpent: { increment: deductibleRupees },
        },
      });

      const txn = await tx.walletTransaction.create({
        data: {
          walletId: wallet.id,
          userId: data.ownerId,
          type: TransactionType.DEBIT,
          category: WalletTransactionCategory.REFUND,
          amount: deductibleRupees,
          amountPaise: deductiblePaise,
          balanceAfter: updatedWallet.balance,
          description:
            shortfallPaise > 0
              ? `Booking Cancellation Refund Adjustment: ${data.itemName} (₹${(shortfallPaise / 100).toFixed(2)} recorded as refund liability)`
              : `Booking Cancellation Refund Deduction: ${data.itemName}`,
          referenceId: data.cancellationId,
          referenceType: 'CANCELLATION_REFUND_DEDUCTION',
          idempotencyKey,
          status: TransactionStatus.SUCCESS,
        },
      });

      this.clearUserWalletCache(data.ownerId);
      return txn;
    });
  }

  // 10. Admin: Platform Wallet Summary
  async adminGetSummary() {
    const [wallets, pendingWithdrawals, totalTransactions] = await Promise.all([
      this.prisma.wallet.aggregate({
        _sum: {
          balance: true,
          lockedAmount: true,
          totalAdded: true,
          totalSpent: true,
          totalRefunded: true,
          totalWithdrawn: true,
        },
        _count: { id: true },
      }),
      this.prisma.withdrawalRequest.aggregate({
        where: {
          status: { in: [WithdrawalStatus.PENDING, WithdrawalStatus.PROCESSING] },
        },
        _sum: { amount: true },
        _count: { id: true },
      }),
      this.prisma.walletTransaction.count(),
    ]);

    return {
      totalWallets: wallets._count.id,
      totalBalanceLiability: Math.round((wallets._sum.balance || 0) * 100) / 100,
      totalLockedInWithdrawals: Math.round((wallets._sum.lockedAmount || 0) * 100) / 100,
      totalMoneyAdded: Math.round((wallets._sum.totalAdded || 0) * 100) / 100,
      totalMoneySpent: Math.round((wallets._sum.totalSpent || 0) * 100) / 100,
      totalRefundsProcessed: Math.round((wallets._sum.totalRefunded || 0) * 100) / 100,
      totalAmountWithdrawn: Math.round((wallets._sum.totalWithdrawn || 0) * 100) / 100,
      pendingWithdrawalCount: pendingWithdrawals._count.id,
      pendingWithdrawalAmount: Math.round((pendingWithdrawals._sum.amount || 0) * 100) / 100,
      totalTransactionsRecorded: totalTransactions,
    };
  }

  // 11. Admin: Review and Process Withdrawal Requests
  async adminGetWithdrawals(status?: WithdrawalStatus) {
    return await this.prisma.withdrawalRequest.findMany({
      where: status ? { status } : undefined,
      include: {
        user: {
          select: {
            id: true,
            name: true,
            email: true,
            mobile: true,
          },
        },
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async adminProcessWithdrawal(id: string, dto: AdminProcessWithdrawalDto) {
    const req = await this.prisma.withdrawalRequest.findUnique({
      where: { id },
    });

    if (!req) {
      throw new NotFoundException(`Withdrawal request with ID '${id}' not found`);
    }
    if (dto.action === 'APPROVE') {
      throw new BadRequestException('Withdrawals are paid through RazorpayX and cannot be manually approved');
    }
    const canReject =
      req.status === WithdrawalStatus.PENDING ||
      req.status === WithdrawalStatus.PROCESSING;
    if (!canReject) {
      throw new BadRequestException(`Withdrawal request is already ${req.status}`);
    }

    const res = await this.prisma.$transaction(async (tx) => {
      const updatedRequest = await tx.withdrawalRequest.updateMany({
        where: {
          id: req.id,
          status: req.status,
        },
        data: {
          status: WithdrawalStatus.REVERSED,
          failureReason: dto.failureReason || 'Admin rejected withdrawal request',
          adminNotes: dto.adminNotes,
          processedAt: new Date(),
        },
      });
      if (updatedRequest.count !== 1) {
        throw new BadRequestException('Withdrawal request has already changed');
      }

      const updatedWallet = await tx.wallet.update({
        where: { id: req.walletId },
        data: {
          lockedAmount: { decrement: req.amount },
          balance: { increment: req.amount },
        },
      });
      await tx.walletTransaction.updateMany({
        where: { referenceId: req.id, category: WalletTransactionCategory.WITHDRAWAL },
        data: { status: TransactionStatus.FAILED },
      });
      await tx.walletTransaction.create({
        data: {
          walletId: req.walletId,
          userId: req.userId,
          type: TransactionType.CREDIT,
          category: WalletTransactionCategory.WITHDRAWAL_REVERSAL,
          amount: req.amount,
          amountPaise: Math.round(req.amount * 100),
          balanceAfter: updatedWallet.balance,
          description: `Withdrawal reversed: ${dto.failureReason || 'Rejected by Admin'}`,
          referenceId: req.id,
          referenceType: 'WITHDRAWAL_REVERSAL',
          status: TransactionStatus.SUCCESS,
        },
      });
      const request = await tx.withdrawalRequest.findUniqueOrThrow({ where: { id: req.id } });
      return {
        message: 'Withdrawal rejected and funds restored to wallet',
        request,
        wallet: updatedWallet,
      };
    });

    this.clearUserWalletCache(req.userId);
    return res;
  }

  // 12. Admin: Manual Financial Adjustment with Audit
  async adminAdjustWallet(dto: AdminWalletAdjustmentDto, adminId?: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: dto.userId },
      include: { wallet: true },
    });

    if (!user) {
      throw new NotFoundException(`User with ID '${dto.userId}' not found`);
    }

    const res = await this.prisma.$transaction(async (tx) => {
      let wallet = user.wallet;
      if (!wallet) {
        wallet = await tx.wallet.create({
          data: { userId: user.id, balance: 0, currency: 'INR' },
        });
      }

      if (dto.type === 'DEBIT' && wallet.balance < dto.amount) {
        throw new BadRequestException(
          `Cannot debit ₹${dto.amount}; user wallet balance is only ₹${wallet.balance}`,
        );
      }

      const updatedWallet = await tx.wallet.update({
        where: { id: wallet.id },
        data: {
          balance: dto.type === 'CREDIT' ? { increment: dto.amount } : { decrement: dto.amount },
          totalAdded: dto.type === 'CREDIT' ? { increment: dto.amount } : undefined,
          totalSpent: dto.type === 'DEBIT' ? { increment: dto.amount } : undefined,
        },
      });

      const txn = await tx.walletTransaction.create({
        data: {
          walletId: wallet.id,
          userId: user.id,
          type: dto.type === 'CREDIT' ? TransactionType.CREDIT : TransactionType.DEBIT,
          category: WalletTransactionCategory.ADJUSTMENT,
          amount: dto.amount,
          amountPaise: Math.round(dto.amount * 100),
          balanceAfter: updatedWallet.balance,
          description: `Admin Adjustment: ${dto.reason}`,
          referenceType: 'ADMIN_ADJUSTMENT',
          status: TransactionStatus.SUCCESS,
          metadata: JSON.stringify({ reason: dto.reason, adjustedByAdminId: adminId || 'admin' }),
        },
      });

      try {
        await tx.notification.create({
          data: {
            userId: user.id,
            title: dto.type === 'CREDIT' ? 'Wallet Credited! 💰' : 'Wallet Debited 💳',
            message:
              dto.type === 'CREDIT'
                ? `₹${dto.amount} has been credited to your wallet by Admin. Reason: ${dto.reason}`
                : `₹${dto.amount} has been debited from your wallet by Admin. Reason: ${dto.reason}`,
            type: 'PAYMENT',
          },
        });
      } catch (_) {}

      return {
        message: 'Wallet adjustment executed successfully',
        transaction: txn,
        wallet: updatedWallet,
      };
    });

    this.clearUserWalletCache(user.id);
    return res;
  }

  // 13. Admin: Get all user wallets with search & pagination
  async adminGetWallets(params: { search?: string; page?: number; limit?: number }) {
    const page = Math.max(1, Number(params.page) || 1);
    const limit = Math.min(100, Math.max(1, Number(params.limit) || 20));
    const skip = (page - 1) * limit;

    const whereUser: Prisma.UserWhereInput = {};
    if (params.search && params.search.trim() !== '') {
      const q = params.search.trim();
      whereUser.OR = [
        { name: { contains: q } },
        { email: { contains: q } },
        { mobile: { contains: q } },
        { id: { contains: q } },
      ];
    }

    const [total, users] = await Promise.all([
      this.prisma.user.count({ where: whereUser }),
      this.prisma.user.findMany({
        where: whereUser,
        select: {
          id: true,
          name: true,
          email: true,
          mobile: true,
          role: true,
          isActive: true,
          createdAt: true,
          wallet: {
            select: {
              id: true,
              balance: true,
              lockedAmount: true,
              currency: true,
              totalAdded: true,
              totalSpent: true,
              totalRefunded: true,
              totalWithdrawn: true,
              updatedAt: true,
            },
          },
        },
        orderBy: { createdAt: 'desc' },
        skip,
        take: limit,
      }),
    ]);

    const items = users.map((u) => ({
      userId: u.id,
      name: u.name,
      email: u.email,
      mobile: u.mobile,
      role: u.role,
      isActive: u.isActive,
      userCreatedAt: u.createdAt,
      walletId: u.wallet?.id || null,
      balance: u.wallet?.balance ?? 0,
      lockedAmount: u.wallet?.lockedAmount ?? 0,
      availableBalance: Math.max(0, u.wallet?.balance ?? 0),
      currency: u.wallet?.currency || 'INR',
      totalAdded: u.wallet?.totalAdded ?? 0,
      totalSpent: u.wallet?.totalSpent ?? 0,
      totalRefunded: u.wallet?.totalRefunded ?? 0,
      totalWithdrawn: u.wallet?.totalWithdrawn ?? 0,
      walletUpdatedAt: u.wallet?.updatedAt || null,
    }));

    return {
      items,
      pagination: {
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  // 14. Admin: Get transactions ledger for specific user
  async adminGetUserTransactions(userId: string, page = 1, limit = 20) {
    const p = Math.max(1, Number(page) || 1);
    const l = Math.min(100, Math.max(1, Number(limit) || 20));
    const skip = (p - 1) * l;

    const [total, transactions] = await Promise.all([
      this.prisma.walletTransaction.count({ where: { userId } }),
      this.prisma.walletTransaction.findMany({
        where: { userId },
        orderBy: { createdAt: 'desc' },
        skip,
        take: l,
      }),
    ]);

    return {
      transactions,
      pagination: {
        total,
        page: p,
        limit: l,
        totalPages: Math.ceil(total / l),
      },
    };
  }

  /**
   * Hashes a wallet PIN asynchronously using scrypt with a random 16-byte salt.
   */
  private async hashWalletPinAsync(pin: string): Promise<string> {
    const salt = crypto.randomBytes(16).toString('hex');
    const derived = (await scryptAsync(pin.trim(), salt, 32)) as Buffer;
    return `scrypt:${salt}:${derived.toString('hex')}`;
  }

  /**
   * Verifies a wallet PIN against either scrypt:salt:hash or legacy HMAC-SHA256 hashes using constant-time comparison.
   */
  private async verifyPinAgainstHash(
    userId: string,
    pin: string,
    storedHash: string,
  ): Promise<{ valid: boolean; isLegacy: boolean }> {
    const cleanPin = pin.trim();
    if (storedHash.startsWith('scrypt:')) {
      const parts = storedHash.split(':');
      if (parts.length !== 3) return { valid: false, isLegacy: false };
      const [, salt, expectedHex] = parts;
      const derived = (await scryptAsync(cleanPin, salt, 32)) as Buffer;
      const expected = Buffer.from(expectedHex, 'hex');
      if (derived.length !== expected.length) return { valid: false, isLegacy: false };
      return { valid: crypto.timingSafeEqual(derived, expected), isLegacy: false };
    }

    // Legacy HMAC-SHA256 compatibility
    const legacySalt = `playxera_wallet_user_${userId}_salt_secure`;
    const legacyDigest = crypto
      .createHmac('sha256', legacySalt)
      .update(cleanPin)
      .digest('hex');
    const a = Buffer.from(legacyDigest, 'hex');
    const b = Buffer.from(storedHash, 'hex');
    if (a.length !== b.length) return { valid: false, isLegacy: true };
    return { valid: crypto.timingSafeEqual(a, b), isLegacy: true };
  }

  private async assertAndVerifyWalletPin(
    wallet: {
      id?: string;
      pinHash: string | null;
      pinFailedAttempts?: number;
      pinLockedUntil?: Date | null;
    },
    userId: string,
    pin: string,
    invalidMessage: string,
  ): Promise<void> {
    if (!wallet.pinHash) {
      throw new BadRequestException('No wallet PIN is configured.');
    }
    const now = new Date();
    if (wallet.pinLockedUntil && wallet.pinLockedUntil > now) {
      throw new ForbiddenException(
        'Wallet PIN temporarily locked due to too many failed attempts. Please try again later.',
      );
    }

    // Reset expired lockout before evaluating new attempt
    if (wallet.pinLockedUntil && wallet.pinLockedUntil <= now && wallet.id && this.prisma.wallet?.update) {
      await this.prisma.wallet.update({
        where: { id: wallet.id },
        data: { pinFailedAttempts: 0, pinLockedUntil: null },
      });
    }

    const { valid, isLegacy } = await this.verifyPinAgainstHash(userId, pin, wallet.pinHash);
    if (!valid) {
      if (wallet.id && this.prisma.wallet?.update) {
        const updated = await this.prisma.wallet.update({
          where: { id: wallet.id },
          data: {
            pinFailedAttempts: { increment: 1 },
          },
          select: { pinFailedAttempts: true },
        });
        if ((updated?.pinFailedAttempts ?? 0) >= 5) {
          await this.prisma.wallet.update({
            where: { id: wallet.id },
            data: { pinLockedUntil: new Date(Date.now() + 15 * 60 * 1000) },
          });
        }
      }
      throw new BadRequestException(invalidMessage);
    }

    // Reset attempt counter & upgrade legacy HMAC-SHA256 hash to scrypt on valid verification
    if (
      wallet.id &&
      this.prisma.wallet?.update &&
      ((wallet.pinFailedAttempts ?? 0) > 0 || wallet.pinLockedUntil || isLegacy)
    ) {
      const upgradedHash = isLegacy ? await this.hashWalletPinAsync(pin) : undefined;
      await this.prisma.wallet.update({
        where: { id: wallet.id },
        data: {
          pinFailedAttempts: 0,
          pinLockedUntil: null,
          ...(upgradedHash ? { pinHash: upgradedHash } : {}),
        },
      });
    }
  }

  /**
   * Get wallet PIN status (isPinSet, isPinEnabled, pinSetAt)
   */
  async getPinStatus(rawUserId: string) {
    const userId = await this.resolveValidUserId(rawUserId);
    const wallet = await this.prisma.wallet.findUnique({ where: { userId } });
    return {
      isPinSet: Boolean(wallet?.pinHash && wallet.pinHash.length > 0),
      isPinEnabled: Boolean(wallet?.isPinEnabled && wallet.pinHash),
      pinSetAt: wallet?.pinSetAt,
      isLocked: Boolean(wallet?.pinLockedUntil && wallet.pinLockedUntil > new Date()),
      pinLockedUntil: wallet?.pinLockedUntil ?? null,
    };
  }

  /**
   * Set or update wallet PIN for current user
   */
  async setWalletPin(rawUserId: string, dto: SetWalletPinDto) {
    const userId = await this.resolveValidUserId(rawUserId);
    if (!dto.pin || !/^\d{4,6}$/.test(dto.pin.trim())) {
      throw new BadRequestException('Wallet PIN must be 4 to 6 numeric digits');
    }

    let wallet = await this.prisma.wallet.findUnique({ where: { userId } });
    if (!wallet) {
      await this.getWallet(userId);
      wallet = await this.prisma.wallet.findUnique({ where: { userId } });
    }

    // Require existing PIN when updating an already-configured PIN
    if (wallet?.pinHash) {
      if (!dto.oldPin) {
        throw new BadRequestException(
          'Existing PIN is required to update your wallet PIN',
        );
      }
      await this.assertAndVerifyWalletPin(
        wallet,
        userId,
        dto.oldPin,
        'Incorrect existing PIN',
      );
    }

    const newHashedPin = await this.hashWalletPinAsync(dto.pin);

    const updated = await this.prisma.wallet.update({
      where: { userId },
      data: {
        pinHash: newHashedPin,
        isPinEnabled: true,
        pinSetAt: new Date(),
        pinFailedAttempts: 0,
        pinLockedUntil: null,
      },
    });

    this.clearUserWalletCache(userId);

    return {
      message: 'Wallet PIN set successfully',
      isPinSet: true,
      isPinEnabled: updated.isPinEnabled,
    };
  }

  /**
   * Verify wallet PIN before sensitive actions (payments, withdrawals)
   */
  async verifyWalletPin(rawUserId: string, dto: VerifyWalletPinDto) {
    const userId = await this.resolveValidUserId(rawUserId);
    const wallet = await this.prisma.wallet.findUnique({ where: { userId } });

    if (!wallet || !wallet.pinHash) {
      return {
        verified: false,
        isPinSet: false,
        message: 'No wallet PIN is configured. Please set a PIN first.',
      };
    }

    await this.assertAndVerifyWalletPin(
      wallet,
      userId,
      dto.pin,
      'Invalid Wallet PIN. Please try again.',
    );

    return {
      verified: true,
      isPinSet: true,
      isPinEnabled: wallet.isPinEnabled,
      message: 'PIN verified successfully',
    };
  }

  /**
   * Toggle or update PIN settings
   */
  async updatePinSettings(rawUserId: string, dto: UpdateWalletPinSettingsDto) {
    const userId = await this.resolveValidUserId(rawUserId);
    const wallet = await this.prisma.wallet.findUnique({ where: { userId } });

    if (!wallet) {
      throw new NotFoundException('Wallet not found');
    }

    if (dto.isPinEnabled && !wallet.pinHash) {
      throw new BadRequestException(
        'Cannot enable PIN requirement without setting a PIN first',
      );
    }

    if (dto.isPinEnabled === false && wallet.pinHash) {
      if (!dto.pin) {
        throw new BadRequestException(
          'Current wallet PIN is required to disable PIN protection',
        );
      }
      await this.assertAndVerifyWalletPin(
        wallet,
        userId,
        dto.pin,
        'Invalid Wallet PIN. Cannot disable PIN protection.',
      );
    }

    const updated = await this.prisma.wallet.update({
      where: { userId },
      data: {
        isPinEnabled:
          dto.isPinEnabled !== undefined ? dto.isPinEnabled : wallet.isPinEnabled,
      },
    });

    this.clearUserWalletCache(userId);

    return {
      isPinSet: Boolean(updated.pinHash),
      isPinEnabled: updated.isPinEnabled,
      message: 'Wallet security settings updated',
    };
  }

}
