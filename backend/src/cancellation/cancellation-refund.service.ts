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

  private getPartnerRefundAmountPaise(
    booking: { groundBaseAmountPaise?: number | null } | null,
    refundAmountPaise: number,
    refundPercentage: number,
  ): number {
    if (booking?.groundBaseAmountPaise == null) return refundAmountPaise;
    return Math.round(booking.groundBaseAmountPaise * (refundPercentage / 100));
  }

  private getRefundWalletReference(
    cancellationId: string,
    refund: { provider: string; idempotencyKey: string },
  ): string {
    if (refund.provider !== 'ADMIN_OVERRIDE') return cancellationId;
    return refund.idempotencyKey.startsWith(`admin_override_${cancellationId}_`)
      ? refund.idempotencyKey
      : `override_${cancellationId}`;
  }

  private async getRefundWalletCredits(userId: string, references: string[]) {
    if (references.length === 0) return [];
    return this.prisma.walletTransaction.findMany({
      where: {
        userId,
        type: 'CREDIT',
        category: 'REFUND',
        referenceId: { in: [...new Set(references)] },
      },
      select: { referenceId: true, amountPaise: true },
    });
  }

  private async debitGroundPartnerRefund(
    booking: {
      ground?: { ownerId?: string | null } | null;
      venueName?: string | null;
    } | null,
    referenceId: string,
    amountPaise: number,
  ): Promise<void> {
    const ownerId = booking?.ground?.ownerId;
    if (!ownerId || amountPaise <= 0) return;

    const debit = await this.walletService.debitPartnerCancellationRefund({
      ownerId,
      refundAmountRupees: amountPaise / 100,
      cancellationId: referenceId,
      itemName: booking.venueName || 'Ground Booking',
    });
    if (!debit) {
      throw new BadRequestException('Partner refund debit could not be completed');
    }
  }

  private getScheduledStartTime(dateValue: Date | string, timeValue: string): Date {
    const date = dateValue instanceof Date
      ? dateValue.toISOString().slice(0, 10)
      : dateValue.slice(0, 10);
    const time = /^(\d{1,2}):(\d{2})\s*(AM|PM)?$/i.exec(timeValue.trim());
    if (!time) throw new BadRequestException('Booking start time is invalid');

    let hours = Number(time[1]);
    const minutes = Number(time[2]);
    const period = time[3]?.toUpperCase();
    if (minutes > 59 || hours > (period ? 12 : 23) || (period && hours < 1)) {
      throw new BadRequestException('Booking start time is invalid');
    }
    if (period === 'PM' && hours < 12) hours += 12;
    if (period === 'AM' && hours === 12) hours = 0;

    const utcMidnight = Date.parse(`${date}T00:00:00.000Z`);
    if (
      !/^\d{4}-\d{2}-\d{2}$/.test(date) ||
      !Number.isFinite(utcMidnight) ||
      new Date(utcMidnight).toISOString().slice(0, 10) !== date
    ) {
      throw new BadRequestException('Booking date is invalid');
    }

    // Booking times are India-local; convert them to a UTC instant without host timezone dependence.
    return new Date(utcMidnight + (hours * 60 + minutes - 330) * 60_000);
  }

  async calculateCancellationQuote(
    bookingId: string,
    initiatorId: string,
    initiatorRole: Role,
  ) {
    let isCoachBooking = false;
    let coachBooking: any = null;

    let booking = await this.prisma.booking.findUnique({
      where: { id: bookingId },
      include: {
        ground: true,
        user: true,
      },
    });

    if (!booking) {
      coachBooking = await this.prisma.coachBooking.findUnique({
        where: { id: bookingId },
        include: {
          coach: { include: { user: true } },
          player: true,
        },
      });
      if (coachBooking) {
        isCoachBooking = true;
      } else {
        throw new NotFoundException(`Booking with ID '${bookingId}' not found`);
      }
    }

    const currentStatus = isCoachBooking ? coachBooking.status : booking!.status;
    if ((currentStatus as string) === 'CANCELLED') {
      throw new BadRequestException('Booking is already cancelled');
    }

    if ((currentStatus as string) === 'COMPLETED') {
      throw new BadRequestException('Cannot cancel a completed booking');
    }

    // Permission check: Customer, Owner, Coach, or Admin
    const bookingUserId = isCoachBooking ? coachBooking.playerId : booking!.userId;
    const isCustomer = !!initiatorId && initiatorId !== 'system-user-id' && bookingUserId === initiatorId;
    const isOwner = isCoachBooking
      ? (coachBooking.coach?.userId === initiatorId)
      : (booking!.ground?.ownerId === initiatorId);
    const isAdmin = initiatorRole === Role.ADMIN;

    if (!isCustomer && !isOwner && !isAdmin) {
      throw new ForbiddenException(
        'You do not have permission to cancel or quote this booking',
      );
    }

    // Booking dates/times are stored as India-local calendar values.
    let startDateTime: Date;
    let venueName: string;
    let originalAmount: number;

    if (isCoachBooking) {
      venueName = `Coach Session (${coachBooking.coach?.user?.name || 'Coach'})`;
      originalAmount = coachBooking.amount || 0;
      const bDateStr = coachBooking.date || new Date().toISOString().split('T')[0];
      startDateTime = this.getScheduledStartTime(
        bDateStr,
        coachBooking.startTime || '10:00',
      );
    } else {
      venueName = booking!.venueName || 'Sports Venue';
      originalAmount = booking!.amount || 0;
      startDateTime = this.getScheduledStartTime(
        booking!.bookingDate,
        booking!.startTime || '00:00',
      );
    }

    const now = new Date();
    const hoursRemaining =
      (startDateTime.getTime() - now.getTime()) / (1000 * 60 * 60);

    let applicableRule: string;
    let ruleDescription: string;
    let refundPercentage: number;

    // RULE D applies only when the actual booking owner/coach or an admin cancels.
    if (isOwner || isAdmin) {
      applicableRule = 'RULE_D_OWNER_CANCEL';
      refundPercentage = 100;
      ruleDescription =
        'Rule D: 100% refund due to Organizer, Ground Owner, Coach, or Platform Administrator cancellation.';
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
    const originalAmountPaise = Math.round(originalAmount * 100);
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

    const bookingNumPrefix = isCoachBooking ? 'CCH' : 'GRD';

    return {
      bookingId,
      bookingNumber: `${bookingNumPrefix}-${bookingId.substring(0, bookingId.length > 8 ? 8 : bookingId.length).toUpperCase()}`,
      venueName,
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
    const existingReq = await this.prisma.cancellationRequest.findFirst({
      where: { OR: [{ bookingId }, { coachBookingId: bookingId }] },
      include: { refundTransactions: true },
    });
    if (existingReq) {
      if (
        initiatorRole !== Role.ADMIN &&
        initiatorId !== existingReq.userId &&
        initiatorId !== existingReq.initiatorId
      ) {
        throw new ForbiddenException('You do not have permission to retry this cancellation refund');
      }

      const refundTx = existingReq.refundTransactions[0];
      let updatedRefund = refundTx || null;
      if (refundTx) {
        const walletCredit = await this.prisma.walletTransaction.findFirst({
          where: {
            userId: existingReq.userId,
            referenceId: existingReq.id,
            category: 'REFUND',
          },
        });

        if (!walletCredit) {
          try {
            await this.walletService.processRefundToWallet(
              existingReq.userId,
              existingReq.id,
              refundTx.amountPaise,
              existingReq.reason,
            );
          } catch (error) {
            this.logger.error(
              `Refund retry failed for cancellation ${existingReq.id}: ${error instanceof Error ? error.message : String(error)}`,
            );
            return {
              message: 'Cancellation is complete; refund is pending processing',
              cancellation: existingReq,
              refundTransaction: refundTx,
            };
          }
        }

        if (refundTx.status !== RefundStatus.SUCCESS) {
          updatedRefund = await this.prisma.refundTransaction.update({
            where: { id: refundTx.id },
            data: { status: RefundStatus.SUCCESS, failureReason: null },
          });
        }
        await this.prisma.cancellationRequest.update({
          where: { id: existingReq.id },
          data: { status: CancellationStatus.PROCESSED },
        });

        const existingBooking = await this.prisma.booking.findUnique({
          where: { id: bookingId },
          include: { ground: true },
        });
        if (existingBooking?.ground?.ownerId) {
          await this.walletService.debitPartnerCancellationRefund({
            ownerId: existingBooking.ground.ownerId,
            refundAmountRupees:
              this.getPartnerRefundAmountPaise(
                existingBooking,
                refundTx.amountPaise,
                existingReq.refundPercentage,
              ) / 100,
            cancellationId: existingReq.id,
            itemName: existingBooking.venueName || 'Ground Booking',
          }).catch((error) => {
            this.logger.error(
              `Partner refund adjustment failed for cancellation ${existingReq.id}: ${error instanceof Error ? error.message : String(error)}`,
            );
          });
        }
      }

      return {
        message: 'Cancellation already processed',
        cancellation: existingReq,
        refundTransaction: updatedRefund,
      };
    }

    // 1. Re-evaluate quote on the backend as source of truth
    const quote = await this.calculateCancellationQuote(
      bookingId,
      initiatorId,
      initiatorRole,
    );

    let isCoachBooking = false;
    let coachBooking: any = null;
    let booking = await this.prisma.booking.findUnique({
      where: { id: bookingId },
      include: { ground: true },
    });

    if (!booking) {
      coachBooking = await this.prisma.coachBooking.findUnique({
        where: { id: bookingId },
        include: { coach: { include: { user: true } } },
      });
      if (coachBooking) {
        isCoachBooking = true;
      } else {
        throw new NotFoundException('Booking not found');
      }
    }

    const bookingUserId = isCoachBooking ? coachBooking.playerId : booking!.userId;

    const startDateTime = new Date(quote.scheduledStartTime);
    let validInitiatorId = bookingUserId;
    if (initiatorId && initiatorId !== 'system-user-id') {
      const u = await this.prisma.user.findUnique({ where: { id: initiatorId } });
      if (u) validInitiatorId = u.id;
    }

    let validPolicyVersionId = quote.policyVersionId;
    if (policyVersionId) {
      const pv = await this.prisma.policyVersion.findUnique({ where: { id: policyVersionId } });
      if (pv) validPolicyVersionId = pv.id;
    }

    // 3. Atomically cancel booking, record cancellation request & refund transaction
    const result = await this.prisma.$transaction(async (tx) => {
      // a. Mark booking as CANCELLED
      let updatedBooking: any;
      if (isCoachBooking) {
        const updateResult = await tx.coachBooking.updateMany({
          where: { id: bookingId, status: coachBooking.status },
          data: {
            status: 'CANCELLED',
            cancelledAt: new Date(),
            cancelReason: reason,
          },
        });
        if (updateResult.count !== 1) {
          throw new BadRequestException('Booking status changed; reload and retry');
        }
        updatedBooking = await tx.coachBooking.findUnique({
          where: { id: bookingId },
        });
      } else {
        const updateResult = await tx.booking.updateMany({
          where: { id: bookingId, status: booking!.status },
          data: { status: 'CANCELLED' },
        });
        if (updateResult.count !== 1) {
          throw new BadRequestException('Booking status changed; reload and retry');
        }
        updatedBooking = await tx.booking.findUnique({ where: { id: bookingId } });
      }

      // b. Create cancellation request
      const cancellation = await tx.cancellationRequest.create({
        data: {
          bookingId: isCoachBooking ? null : bookingId,
          coachBookingId: isCoachBooking ? bookingId : null,
          bookingType: isCoachBooking ? 'COACH' : (booking?.bookingType || 'GROUND'),
          userId: bookingUserId,
          initiatorId: validInitiatorId,
          initiatorRole,
          reason,
          policyVersionId: validPolicyVersionId,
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
              ? CancellationStatus.APPROVED
              : CancellationStatus.PROCESSED,
        },
      });

      // c. Create refund transaction if refundAmount > 0
      let refundTx: any = null;
      if (quote.refundAmountPaise > 0) {
        const idempotencyKey = `ref_${cancellation.id}`;
        refundTx = await tx.refundTransaction.create({
          data: {
            cancellationRequestId: cancellation.id,
            userId: bookingUserId,
            amountPaise: quote.refundAmountPaise,
            currency: 'INR',
            provider: 'WALLET_INSTANT_CREDIT',
            providerReference: `REF-${bookingId.substring(0, bookingId.length > 8 ? 8 : bookingId.length).toUpperCase()}`,
            idempotencyKey,
            status: RefundStatus.PENDING,
            failureReason: null,
          },
        });
      }

      // d. In-app Notification for Cancellation & Refund
      const refundMsg =
        quote.refundAmountPaise > 0
          ? `Calculated refund: ₹${quote.refundAmountRupees} (${quote.refundPercentage}%). Your refund is being processed.`
          : `Under ${quote.applicableRule}, 0% standard refund applies.`;

      await tx.notification.create({
        data: {
          userId: bookingUserId,
          title: 'Booking Cancelled',
          message: `Your booking for ${quote.venueName} has been cancelled. ${refundMsg}`,
          type: 'REFUND',
          metadata: {
            bookingId,
            cancellationId: cancellation.id,
            refundAmountPaise: quote.refundAmountPaise,
            refundAmountRupees: quote.refundAmountRupees,
            applicableRule: quote.applicableRule,
          },
        },
      });

      if (!isCoachBooking && booking?.ground?.ownerId && booking.ground.ownerId !== bookingUserId) {
        await tx.notification.create({
          data: {
            userId: booking.ground.ownerId,
            title: 'Ground Booking Cancelled Just Now 🏟️',
            message: `Booking for ${quote.venueName} has been cancelled by the user.`,
            type: 'GROUND_BOOKING',
            metadata: {
              bookingId,
              cancellationId: cancellation.id,
              groundId: booking.ground.id,
            },
          },
        }).catch(() => null);
      } else if (isCoachBooking && coachBooking?.coach?.userId && coachBooking.coach.userId !== bookingUserId) {
        await tx.notification.create({
          data: {
            userId: coachBooking.coach.userId,
            title: 'Coach Session Cancelled Just Now 👤',
            message: `Coaching session for ${quote.venueName} has been cancelled.`,
            type: 'COACHING_BOOKING',
            metadata: {
              bookingId,
              cancellationId: cancellation.id,
            },
          },
        }).catch(() => null);
      }

      return {
        booking: updatedBooking,
        cancellation,
        refundTransaction: refundTx,
        quote,
      };
    });

    let refundTransaction = result.refundTransaction;
    if (result.quote.refundAmountPaise > 0) {
      try {
        await this.walletService.processRefundToWallet(
          bookingUserId,
          result.cancellation.id,
          result.quote.refundAmountPaise,
          result.quote.ruleDescription || result.quote.applicableRule,
        );

        refundTransaction = await this.prisma.refundTransaction.update({
          where: { id: result.refundTransaction.id },
          data: { status: RefundStatus.SUCCESS, failureReason: null },
        });
        await this.prisma.cancellationRequest.update({
          where: { id: result.cancellation.id },
          data: { status: CancellationStatus.PROCESSED },
        });

        if (!isCoachBooking && booking?.ground?.ownerId) {
          await this.walletService.debitPartnerCancellationRefund({
            ownerId: booking.ground.ownerId,
            refundAmountRupees:
              this.getPartnerRefundAmountPaise(
                booking,
                result.quote.refundAmountPaise,
                result.quote.refundPercentage,
              ) / 100,
            cancellationId: result.cancellation.id,
            itemName: result.quote.venueName || 'Ground Booking',
          }).catch((error) => {
            this.logger.error(
              `Partner refund adjustment failed for cancellation ${result.cancellation.id}: ${error instanceof Error ? error.message : String(error)}`,
            );
          });
        }
      } catch (error) {
        this.logger.error(
          `Failed to credit refund for cancellation ${result.cancellation.id}: ${error instanceof Error ? error.message : String(error)}`,
        );
      }
    }

    return {
      message: result.quote.refundAmountPaise > 0 && refundTransaction?.status !== RefundStatus.SUCCESS
        ? 'Booking cancelled; refund is pending processing'
        : 'Booking cancelled and refund processed per policy',
      booking: result.booking,
      cancellation: result.cancellation,
      refundTransaction,
      quote: result.quote,
    };
  }

  async getBookingRefundStatus(bookingId: string, userId: string, role: Role) {
    const booking = await this.prisma.booking.findUnique({
      where: { id: bookingId },
    });
    const coachBooking = booking
      ? null
      : await this.prisma.coachBooking.findUnique({
          where: { id: bookingId },
          include: { coach: { select: { userId: true } } },
        });
    if (!booking && !coachBooking) throw new NotFoundException('Booking not found');

    const isAuthorized =
      role === Role.ADMIN ||
      booking?.userId === userId ||
      coachBooking?.playerId === userId ||
      coachBooking?.coach.userId === userId;
    if (!isAuthorized) {
      throw new ForbiddenException(
        'You do not have permission to view refund status for this booking',
      );
    }

    const cancellation = await this.prisma.cancellationRequest.findFirst({
      where: booking ? { bookingId } : { coachBookingId: bookingId },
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
        status: booking?.status ?? coachBooking?.status,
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
      include: {
        refundTransactions: true,
        user: true,
        booking: { include: { ground: true } },
      },
    });

    if (!cancellation) {
      throw new NotFoundException(`Cancellation request '${id}' not found`);
    }

    let newStatus: CancellationStatus = cancellation.status;
    let overrideAmountPaise = cancellation.refundAmountPaise;

    if (dto.action === 'APPROVE') {
      let refund = cancellation.refundTransactions.find(
        (transaction) =>
          transaction.provider !== 'ADMIN_OVERRIDE' &&
          transaction.status !== RefundStatus.CANCELLED,
      );
      if (!refund) {
        refund = cancellation.refundTransactions.find(
          (transaction) => transaction.status !== RefundStatus.CANCELLED,
        );
      }
      if (!refund && cancellation.refundAmountPaise > 0) {
        const idempotencyKey = `admin_approve_${id}`;
        refund = await this.prisma.refundTransaction.upsert({
          where: { idempotencyKey },
          create: {
            cancellationRequestId: id,
            userId: cancellation.userId,
            amountPaise: cancellation.refundAmountPaise,
            currency: 'INR',
            provider: 'WALLET_INSTANT_CREDIT',
            providerReference: `ADM-${adminId.substring(0, 6)}`,
            idempotencyKey,
            status: RefundStatus.PENDING,
          },
          update: {},
        });
      }

      if (refund) {
        const referenceId = this.getRefundWalletReference(id, refund);
        const partnerAmountPaise = this.getPartnerRefundAmountPaise(
          cancellation.booking,
          refund.amountPaise,
          cancellation.refundPercentage,
        );
        await this.walletService.processRefundToWallet(
          cancellation.userId,
          referenceId,
          refund.amountPaise,
          dto.reason,
        );
        await this.debitGroundPartnerRefund(
          cancellation.booking,
          id,
          partnerAmountPaise,
        );
        await this.prisma.refundTransaction.update({
          where: { id: refund.id },
          data: {
            status: RefundStatus.SUCCESS,
            failureReason: null,
            processedAt: new Date(),
          },
        });
      }
      newStatus = CancellationStatus.PROCESSED;
    } else if (dto.action === 'REJECT') {
      const refundReferences = [
        id,
        `override_${id}`,
        ...cancellation.refundTransactions.map((transaction) =>
          this.getRefundWalletReference(id, transaction),
        ),
      ];
      const credits = await this.getRefundWalletCredits(
        cancellation.userId,
        refundReferences,
      );
      if (credits.some((credit) => (credit.amountPaise ?? 0) > 0)) {
        throw new BadRequestException('A credited refund cannot be rejected');
      }
      newStatus = CancellationStatus.REJECTED;
      if (cancellation.refundTransactions.length > 0) {
        await this.prisma.refundTransaction.updateMany({
          where: { cancellationRequestId: id },
          data: {
            status: RefundStatus.CANCELLED,
            failureReason: dto.reason,
          },
        });
      }
    } else if (dto.action === 'OVERRIDE') {
      newStatus = CancellationStatus.PROCESSED;
      const pct = dto.overrideRefundPercent ?? 100;
      overrideAmountPaise = Math.round(
        cancellation.eligibleAmountPaise * (pct / 100),
      );
      const overrideReference = `admin_override_${id}_${overrideAmountPaise}`;
      const refundReferences = [
        id,
        `override_${id}`,
        overrideReference,
        ...cancellation.refundTransactions.map((transaction) =>
          this.getRefundWalletReference(id, transaction),
        ),
      ];
      const credits = await this.getRefundWalletCredits(
        cancellation.userId,
        refundReferences,
      );
      const creditedAmountPaise = credits.reduce(
        (total, credit) => total + (credit.amountPaise ?? 0),
        0,
      );
      if (overrideAmountPaise < creditedAmountPaise) {
        throw new BadRequestException(
          'Override refund cannot be lower than the amount already credited',
        );
      }

      for (const transaction of cancellation.refundTransactions) {
        const referenceId = this.getRefundWalletReference(id, transaction);
        const hasWalletCredit = credits.some(
          (credit) => credit.referenceId === referenceId,
        );
        if (hasWalletCredit && transaction.status !== RefundStatus.SUCCESS) {
          await this.prisma.refundTransaction.update({
            where: { id: transaction.id },
            data: {
              status: RefundStatus.SUCCESS,
              failureReason: null,
              processedAt: new Date(),
            },
          });
        } else if (!hasWalletCredit && transaction.status !== RefundStatus.CANCELLED) {
          await this.prisma.refundTransaction.update({
            where: { id: transaction.id },
            data: {
              status: RefundStatus.CANCELLED,
              failureReason: 'Superseded by admin override',
            },
          });
        }
      }

      const ownerId = cancellation.booking?.ground?.ownerId;
      let partnerRefundDeltaPaise = 0;
      if (ownerId) {
        const partnerDebits = await this.prisma.walletTransaction.findMany({
          where: {
            userId: ownerId,
            type: 'DEBIT',
            category: 'REFUND',
            referenceType: 'CANCELLATION_REFUND_DEDUCTION',
            OR: [
              { referenceId: id },
              { referenceId: `override_${id}` },
              { referenceId: { startsWith: `admin_override_${id}_` } },
            ],
          },
          select: { amountPaise: true },
        });
        const partnerRefundedPaise = partnerDebits.reduce(
          (total, debit) => total + (debit.amountPaise ?? 0),
          0,
        );
        const targetPartnerRefundPaise = this.getPartnerRefundAmountPaise(
          cancellation.booking,
          overrideAmountPaise,
          pct,
        );
        if (targetPartnerRefundPaise < partnerRefundedPaise) {
          throw new BadRequestException(
            'Override refund cannot reduce an existing partner refund debit',
          );
        }
        partnerRefundDeltaPaise =
          targetPartnerRefundPaise - partnerRefundedPaise;
      }

      const overrideRefund = await this.prisma.refundTransaction.findUnique({
        where: { idempotencyKey: overrideReference },
      });
      let refund = overrideRefund;
      const additionalRefundPaise = overrideAmountPaise - creditedAmountPaise;
      if (!refund && additionalRefundPaise > 0) {
        refund = await this.prisma.refundTransaction.create({
          data: {
            cancellationRequestId: id,
            userId: cancellation.userId,
            amountPaise: additionalRefundPaise,
            currency: 'INR',
            provider: 'ADMIN_OVERRIDE',
            providerReference: `ADM-${adminId.substring(0, 6)}`,
            idempotencyKey: overrideReference,
            status: RefundStatus.PENDING,
          },
        });
      }
      if (refund) {
        await this.walletService.processRefundToWallet(
          cancellation.userId,
          overrideReference,
          refund.amountPaise,
          dto.reason,
        );
      }
      await this.debitGroundPartnerRefund(
        cancellation.booking,
        overrideReference,
        partnerRefundDeltaPaise,
      );
      if (refund) {
        await this.prisma.refundTransaction.update({
          where: { id: refund.id },
          data: {
            status: RefundStatus.SUCCESS,
            failureReason: null,
            processedAt: new Date(),
          },
        });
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
        refundPercentage:
          dto.action === 'OVERRIDE'
            ? dto.overrideRefundPercent ?? 100
            : cancellation.refundPercentage,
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
