import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class WalletService {
  constructor(private readonly prisma: PrismaService) {}

  private async resolveValidUserId(userId?: string): Promise<string> {
    if (userId && userId !== 'system-user-id') {
      const user = await this.prisma.user.findUnique({ where: { id: userId } });
      if (user) return user.id;
    }
    const firstUser = await this.prisma.user.findFirst();
    if (firstUser) return firstUser.id;
    throw new NotFoundException('No valid user found in the system');
  }

  async getWallet(rawUserId: string) {
    const userId = await this.resolveValidUserId(rawUserId);
    let wallet = await this.prisma.wallet.findUnique({
      where: { userId },
      include: {
        transactions: {
          take: 20,
          orderBy: { createdAt: 'desc' },
        },
      },
    });

    if (!wallet) {
      wallet = await this.prisma.wallet.create({
        data: {
          userId,
          balance: 10000.0, // Default starting balance for testing/demo wallet
          currency: 'INR',
        },
        include: {
          transactions: {
            take: 20,
            orderBy: { createdAt: 'desc' },
          },
        },
      });

      // Initial credit transaction
      await this.prisma.walletTransaction.create({
        data: {
          walletId: wallet.id,
          userId,
          type: 'CREDIT',
          amount: 10000.0,
          description: 'Initial Playxera Wallet Welcome Bonus',
          status: 'SUCCESS',
        },
      });
    }

    return wallet;
  }

  async addFunds(userId: string, amount: number) {
    if (amount <= 0) {
      throw new BadRequestException('Amount must be greater than zero');
    }

    const wallet = await this.getWallet(userId);

    const updated = await this.prisma.wallet.update({
      where: { id: wallet.id },
      data: {
        balance: { increment: amount },
      },
      include: {
        transactions: {
          take: 20,
          orderBy: { createdAt: 'desc' },
        },
      },
    });

    await this.prisma.walletTransaction.create({
      data: {
        walletId: wallet.id,
        userId,
        type: 'CREDIT',
        amount,
        description: 'Wallet Top-up Deposit',
        status: 'SUCCESS',
      },
    });

    return updated;
  }

  async payEventFee(userId: string, registrationId: string) {
    const reg = await this.prisma.tournamentRegistration.findUnique({
      where: { id: registrationId },
      include: {
        tournament: true,
        team: true,
      },
    });

    if (!reg) {
      throw new NotFoundException('Tournament registration record not found');
    }

    if (reg.paymentStatus === 'PAID') {
      return { message: 'Payment already completed', registration: reg };
    }

    const feeAmount = reg.paymentAmount > 0 ? reg.paymentAmount : reg.tournament.entryFee;
    if (feeAmount <= 0) {
      // Free event
      const updated = await this.prisma.tournamentRegistration.update({
        where: { id: registrationId },
        data: { paymentStatus: 'PAID' },
      });
      return { message: 'Free event registration confirmed', registration: updated };
    }

    const wallet = await this.getWallet(userId);

    if (wallet.balance < feeAmount) {
      throw new BadRequestException(
        `Insufficient wallet balance (₹${wallet.balance.toFixed(2)}). Entry fee is ₹${feeAmount.toFixed(2)}. Please add funds.`,
      );
    }

    // Deduct from wallet & update registration
    const updatedWallet = await this.prisma.wallet.update({
      where: { id: wallet.id },
      data: { balance: { decrement: feeAmount } },
    });

    const txn = await this.prisma.walletTransaction.create({
      data: {
        walletId: wallet.id,
        userId,
        type: 'DEBIT',
        amount: feeAmount,
        description: `Entry Fee for "${reg.tournament.name}" (${reg.team.name})`,
        referenceId: registrationId,
        status: 'SUCCESS',
      },
    });

    const updatedReg = await this.prisma.tournamentRegistration.update({
      where: { id: registrationId },
      data: {
        paymentStatus: 'PAID',
        transactionId: txn.id,
      },
      include: { tournament: true, team: true },
    });

    // Notify Captain
    try {
      await this.prisma.notification.create({
        data: {
          userId,
          title: 'Event Fee Paid Successfully! 💳',
          message: `Payment of ₹${feeAmount} for "${reg.tournament.name}" completed. Transaction ID: ${txn.id}`,
          type: 'PAYMENT',
        },
      });
    } catch (_) {}

    return {
      message: 'Payment completed successfully',
      wallet: updatedWallet,
      registration: updatedReg,
      transaction: txn,
    };
  }
}
