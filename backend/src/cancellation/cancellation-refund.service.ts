import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
  Logger,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { Role, CancellationStatus, RefundStatus } from '@prisma/client';
import { AdminReviewRefundDto } from './dto/admin-review-refund.dto';
import { WalletService } from '../wallet/wallet.service';

@Injectable()
export class CancellationRefundService {
  private readonly logger = new Logger(CancellationRefundService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly walletService: WalletService,
  ) {}

  async calculateCancellationQuote(
    bookingId: string,
    initiatorId: string,
    initiatorRole: Role,
  ) {
    const booking = await this.prisma.booking.findUnique({
      where: { id: bookingId },
      include: {
        ground: true,
        user: true,
      },
    });

    if (!booking) {
      throw new NotFoundException(`Booking with ID '${bookingId}' not found`);
    }

    if ((booking.status as string) === 'CANCELLED') {
      throw new BadRequestException('Booking is already cancelled');
    }

    if ((booking.status as string) === 'COMPLETED') {
      throw new BadRequestException('Cannot cancel a completed booking');
    }

    // Permission check: Customer, Ground Owner, or Admin
    const isCustomer = booking.userId === initiatorId;
    const isOwner = booking.ground?.ownerId === initiatorId;
    const isAdmin = initiatorRole === Role.ADMIN;

    if (!isCustomer && !isOwner && !isAdmin) {
      throw new ForbiddenException(
        'You do not have permission to cancel or quote this booking',
      );
    }

    // Calculate local scheduled start date & time
    const bookingDate = new Date(booking.bookingDate);
    const [h, m] = (booking.startTime || '00:00').split(':');
    const startDateTime = new Date(bookingDate);
    startDateTime.setHours(parseInt(h, 10), parseInt(m || '0', 10), 0, 0);

    const now = new Date();
    const hoursRemaining =
      (startDateTime.getTime() - now.getTime()) / (1000 * 60 * 60);

    let applicableRule: string;
    let ruleDescription: string;
    let refundPercentage: number;

    // RULE D: Organizer / Ground Owner / Admin cancellation -> 100% refund
    if (isOwner || isAdmin || initiatorRole === Role.GROUND_OWNER || initiatorRole === Role.ORGANIZER) {
      applicableRule = 'RULE_D_OWNER_CANCEL';
      refundPercentage = 100;
      ruleDescription =
        'Rule D: 100% refund due to Organizer, Ground Owner, or Platform Administrator cancellation.';
    } else if (hoursRemaining >= 24) {
      // RULE A: >= 24 hours -> 100% refund
      applicableRule = 'RULE_A_100_PERCENT';
      refundPercentage = 100;
      ruleDescription =
        'Rule A: 100% refund for customer cancellation at least 24 hours prior to scheduled start time.';
    } else if (hoursRemaining >= 12 && hoursRemaining < 24) {
      // RULE B: 12 to 24 hours -> 50% refund
      applicableRule = 'RULE_B_50_PERCENT';
      refundPercentage = 50;
      ruleDescription =
        'Rule B: 50% refund for customer cancellation between 12 and 24 hours prior to scheduled start time.';
    } else {
      // RULE C: < 12 hours -> 0% refund
      applicableRule = 'RULE_C_LESS_THAN_12_HOURS';
      refundPercentage = 0;
      ruleDescription =
        'Rule C: 0% standard refund for customer cancellation less than 12 hours prior to scheduled start time.';
    }

    // Precise integer paise calculation
    const originalAmountPaise = Math.round((booking.amount || 0) * 100);
    const eligibleAmountPaise = originalAmountPaise;
    const refundAmountPaise = Math.round(
      eligibleAmountPaise * (refundPercentage / 100),
    );
    const retainedAmountPaise = eligibleAmountPaise - refundAmountPaise;
    const nonRefundableFeePaise = 0;

    // Get latest published refund policy version
    const policyVersion = await this.prisma.policyVersion.findFirst({
      where: {
        document: { type: 'REFUND_CANCELLATION' },
        isPublished: true,
      },
      orderBy: { createdAt: 'desc' },
    });

    return {
      bookingId: booking.id,
      bookingNumber: `GRD-${booking.id.substring(0, booking.id.length > 8 ? 8 : booking.id.length).toUpperCase()}`,
      venueName: booking.venueName || 'Sports Venue',
      scheduledStartTime: startDateTime.toISOString(),
      hoursRemaining: Math.max(0, parseFloat(hoursRemaining.toFixed(2))),
      applicableRule,
      ruleDescription,
      policyVersionId: policyVersion?.id || null,
      policyVersion: policyVersion?.version || '1.0',
      currency: 'INR',
      originalAmountPaise,
      originalAmountRupees: (originalAmountPaise / 100).toFixed(2),
      eligibleAmountPaise,
      eligibleAmountRupees: (eligibleAmountPaise / 100).toFixed(2),
      refundPercentage,
      refundAmountPaise,
      refundAmountRupees: (refundAmountPaise / 100).toFixed(2),
      retainedAmountPaise,
      retainedAmountRupees: (retainedAmountPaise / 100).toFixed(2),
      nonRefundableFeePaise,
      allowExceptionalReview: refundPercentage === 0,
    };
  }

  async cancelBooking(
    bookingId: string,
    initiatorId: string,
    initiatorRole: Role,
    reason: string,
    policyVersionId?: string,
  ) {
    // 1. Re-evaluate quote on the backend as source of truth
    const quote = await this.calculateCancellationQuote(
      bookingId,
      initiatorId,
      initiatorRole,
    );

    const booking = await this.prisma.booking.findUnique({
      where: { id: bookingId },
    });

    if (!booking) {
      throw new NotFoundException('Booking not found');
    }

    // 2. Check if cancellation already exists for this booking
    const existingReq = await this.prisma.cancellationRequest.findFirst({
      where: { bookingId },
    });
    if (existingReq) {
      throw new BadRequestException(
        'Cancellation request already processed for this booking',
      );
    }

    const startDateTime = new Date(quote.scheduledStartTime);
    const resolvedPolicyVersionId = policyVersionId || quote.policyVersionId;

    // 3. Atomically cancel booking, record cancellation request & refund transaction
    const result = await this.prisma.$transaction(async (tx) => {
      // a. Mark booking as CANCELLED
      const updatedBooking = await tx.booking.update({
        where: { id: bookingId },
        data: { status: 'CANCELLED' },
      });

      // b. Create cancellation request
      const cancellation = await tx.cancellationRequest.create({
        data: {
          bookingId: booking.id,
          bookingType: booking.bookingType || 'GROUND',
          userId: booking.userId,
          initiatorId,
          initiatorRole,
          reason,
          policyVersionId: resolvedPolicyVersionId,
          scheduledStartTime: startDateTime,
          hoursBeforeStart: quote.hoursRemaining,
          originalAmountPaise: quote.originalAmountPaise,
          eligibleAmountPaise: quote.eligibleAmountPaise,
          refundPercentage: quote.refundPercentage,
          refundAmountPaise: quote.refundAmountPaise,
          retainedAmountPaise: quote.retainedAmountPaise,
          nonRefundableFeePaise: quote.nonRefundableFeePaise,
          applicableRule: quote.applicableRule,
          status:
            quote.refundAmountPaise > 0
              ? CancellationStatus.PROCESSED
              : CancellationStatus.APPROVED,
        },
      });

      // c. Create refund transaction if refundAmount > 0
      let refundTx: any = null;
      if (quote.refundAmountPaise > 0) {
        const idempotencyKey = `ref_${booking.id}_${Date.now()}`;
        refundTx = await tx.refundTransaction.create({
          data: {
            cancellationRequestId: cancellation.id,
            userId: booking.userId,
            amountPaise: quote.refundAmountPaise,
            currency: 'INR',
            provider: 'PENDING_GATEWAY_RECONCILIATION',
            providerReference: `REC-${booking.id.substring(0, 8).toUpperCase()}`,
            idempotencyKey,
            status: RefundStatus.PENDING,
            failureReason: null,
          },
        });
      }

      // d. Notification
      const refundMsg =
        quote.refundAmountPaise > 0
          ? `Calculated refund: ₹${quote.refundAmountRupees} (${quote.refundPercentage}%). Status: PENDING provider reconciliation.`
          : `Under ${quote.applicableRule}, 0% standard refund applies.`;

      await tx.notification.create({
        data: {
          userId: booking.userId,
          title: 'Booking Cancelled',
          message: `Your booking for ${booking.venueName || 'ground'} has been cancelled. ${refundMsg}`,
          type: 'GROUND_BOOKING',
          metadata: {
            bookingId: booking.id,
            cancellationId: cancellation.id,
            refundAmountPaise: quote.refundAmountPaise,
          },
        },
      });

      return {
        booking: updatedBooking,
        cancellation,
        refundTransaction: refundTx,
        quote,
      };
    });

    if (result.quote.refundAmountPaise > 0) {
      try {
        await this.walletService.processRefundToWallet(
          booking.userId,
          result.cancellation.id,
          result.quote.refundAmountPaise,
          result.quote.ruleDescription || result.quote.applicableRule,
        );
      } catch (err: any) {
        this.logger.error(`Failed to credit refund to wallet: ${err.message}`);
      }
    }

    return {
      message: 'Booking cancelled and refund processed per policy',
      booking: result.booking,
      cancellation: result.cancellation,
      refundTransaction: result.refundTransaction,
      quote: result.quote,
    };
  }

  async getBookingRefundStatus(bookingId: string, userId: string, role: Role) {
    const booking = await this.prisma.booking.findUnique({
      where: { id: bookingId },
    });

    if (!booking) {
      throw new NotFoundException('Booking not found');
    }

    if (role !== Role.ADMIN && booking.userId !== userId) {
      throw new ForbiddenException(
        'You do not have permission to view refund status for this booking',
      );
    }

    const cancellation = await this.prisma.cancellationRequest.findFirst({
      where: { bookingId },
      include: {
        refundTransactions: true,
        policyVersion: {
          include: { document: true },
        },
      },
    });

    if (!cancellation) {
      return {
        bookingId,
        isCancelled: false,
        status: booking.status,
        message: 'Booking is active and not cancelled.',
      };
    }

    return {
      bookingId,
      isCancelled: true,
      cancellationId: cancellation.id,
      applicableRule: cancellation.applicableRule,
      reason: cancellation.reason,
      cancelledAt: cancellation.cancelledAt,
      hoursBeforeStart: cancellation.hoursBeforeStart,
      originalAmountPaise: cancellation.originalAmountPaise,
      eligibleAmountPaise: cancellation.eligibleAmountPaise,
      refundPercentage: cancellation.refundPercentage,
      refundAmountPaise: cancellation.refundAmountPaise,
      refundAmountRupees: (cancellation.refundAmountPaise / 100).toFixed(2),
      retainedAmountPaise: cancellation.retainedAmountPaise,
      retainedAmountRupees: (cancellation.retainedAmountPaise / 100).toFixed(2),
      status: cancellation.status,
      policyVersion: cancellation.policyVersion?.version || '1.0',
      refundTransactions: cancellation.refundTransactions.map((tx) => ({
        id: tx.id,
        amountPaise: tx.amountPaise,
        amountRupees: (tx.amountPaise / 100).toFixed(2),
        currency: tx.currency,
        provider: tx.provider,
        providerReference: tx.providerReference,
        status: tx.status,
        processedAt: tx.processedAt,
        createdAt: tx.createdAt,
      })),
    };
  }

  // --- Admin Review & Refund Management ---

  async adminGetRefunds(status?: string, page = 1, limit = 20) {
    const skip = (page - 1) * limit;
    const where: any = {};
    if (status && status !== 'ALL') {
      where.status = status as CancellationStatus;
    }

    const [cancellations, total] = await Promise.all([
      this.prisma.cancellationRequest.findMany({
        where,
        include: {
          user: { select: { id: true, name: true, email: true, mobile: true } },
          initiator: { select: { id: true, name: true, role: true } },
          booking: { select: { id: true, venueName: true, startTime: true, endTime: true } },
          refundTransactions: true,
        },
        orderBy: { createdAt: 'desc' },
        skip,
        take: limit,
      }),
      this.prisma.cancellationRequest.count({ where }),
    ]);

    return {
      data: cancellations,
      meta: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit) || 1,
      },
    };
  }

  async adminGetRefundById(id: string) {
    const cancellation = await this.prisma.cancellationRequest.findUnique({
      where: { id },
      include: {
        user: true,
        initiator: true,
        booking: { include: { ground: true } },
        refundTransactions: true,
        policyVersion: { include: { document: true } },
      },
    });

    if (!cancellation) {
      throw new NotFoundException(`Cancellation request '${id}' not found`);
    }

    return cancellation;
  }

  async adminReviewRefund(
    id: string,
    adminId: string,
    dto: AdminReviewRefundDto,
  ) {
    const cancellation = await this.prisma.cancellationRequest.findUnique({
      where: { id },
      include: { refundTransactions: true, user: true },
    });

    if (!cancellation) {
      throw new NotFoundException(`Cancellation request '${id}' not found`);
    }

    let newStatus: CancellationStatus = cancellation.status;
    let overrideAmountPaise = cancellation.refundAmountPaise;

    if (dto.action === 'APPROVE') {
      newStatus = CancellationStatus.APPROVED;
      // If there was a pending transaction, mark as SUCCESS
      if (cancellation.refundTransactions.length > 0) {
        await this.prisma.refundTransaction.updateMany({
          where: { cancellationRequestId: id },
          data: { status: RefundStatus.SUCCESS, processedAt: new Date() },
        });
      }
    } else if (dto.action === 'REJECT') {
      newStatus = CancellationStatus.REJECTED;
      if (cancellation.refundTransactions.length > 0) {
        await this.prisma.refundTransaction.updateMany({
          where: { cancellationRequestId: id },
          data: { status: RefundStatus.CANCELLED, failureReason: dto.reason },
        });
      }
    } else if (dto.action === 'OVERRIDE') {
      newStatus = CancellationStatus.PROCESSED;
      const pct = dto.overrideRefundPercent ?? 100;
      overrideAmountPaise = Math.round(
        cancellation.eligibleAmountPaise * (pct / 100),
      );

      // Create new refund transaction for override amount
      const idempotencyKey = `override_${cancellation.id}_${Date.now()}`;
      await this.prisma.refundTransaction.create({
        data: {
          cancellationRequestId: cancellation.id,
          userId: cancellation.userId,
          amountPaise: overrideAmountPaise,
          currency: 'INR',
          provider: 'ADMIN_OVERRIDE',
          providerReference: `ADM-${adminId.substring(0, 6)}`,
          idempotencyKey,
          status: RefundStatus.SUCCESS,
          processedAt: new Date(),
        },
      });

      if (overrideAmountPaise > 0) {
        try {
          await this.walletService.processRefundToWallet(
            cancellation.userId,
            `override_${cancellation.id}`,
            overrideAmountPaise,
            dto.reason || 'Admin override refund',
          );
        } catch (err: any) {
          this.logger.error(`Failed to credit override refund: ${err.message}`);
        }
      }
    }

    const updated = await this.prisma.cancellationRequest.update({
      where: { id },
      data: {
        status: newStatus,
        reviewNotes: dto.notes || dto.reason,
        reviewedByAdminId: adminId,
        reviewedAt: new Date(),
        refundAmountPaise: overrideAmountPaise,
        retainedAmountPaise:
          cancellation.eligibleAmountPaise - overrideAmountPaise,
      },
    });

    // Audit log
    await this.prisma.policyAuditLog.create({
      data: {
        actorId: adminId,
        action: `ADMIN_REVIEW_${dto.action}`,
        entityType: 'CANCELLATION_REQUEST',
        entityId: id,
        previousState: {
          status: cancellation.status,
          refundAmountPaise: cancellation.refundAmountPaise,
        },
        newState: {
          status: updated.status,
          refundAmountPaise: updated.refundAmountPaise,
          action: dto.action,
        },
        reason: dto.reason,
      },
    });

    // Notify user
    try {
      await this.prisma.notification.create({
        data: {
          userId: cancellation.userId,
          title: `Refund Review Decision: ${dto.action}`,
          message: `Your cancellation request was reviewed by Administrator. Decision: ${dto.action}. Reason: ${dto.reason}. Refund amount: ₹${(overrideAmountPaise / 100).toFixed(2)}.`,
          type: 'CANCELLATION_REFUND',
          metadata: { cancellationId: id, action: dto.action },
        },
      });
    } catch (_) {}

    return {
      message: `Cancellation review executed with action '${dto.action}'`,
      cancellation: updated,
    };
  }
}
