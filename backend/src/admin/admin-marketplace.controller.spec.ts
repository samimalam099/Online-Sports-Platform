import { BadRequestException } from '@nestjs/common';
import { OrderStatus } from '@prisma/client';
import { AdminMarketplaceController } from './admin-marketplace.controller';
import { PrismaService } from '../prisma/prisma.service';
import { MarketplaceService } from '../marketplace/marketplace.service';

describe('AdminMarketplaceController return processing', () => {
  it('does not refund or restock when a return request was already claimed', async () => {
    const tx = {
      order: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'order-id',
          userId: 'user-id',
          status: OrderStatus.RETURN_REQUESTED,
          returnStatus: 'REQUESTED',
          refundStatus: null,
          paymentStatus: 'PAID',
          totalAmount: 100,
          items: [{ productId: 'product-id', quantity: 1 }],
        }),
        updateMany: jest.fn().mockResolvedValue({ count: 0 }),
      },
      product: { findUnique: jest.fn(), update: jest.fn() },
      wallet: { findUnique: jest.fn(), create: jest.fn(), update: jest.fn() },
      walletTransaction: { create: jest.fn() },
    };
    const prisma = {
      $transaction: jest.fn(
        (callback: (transaction: typeof tx) => Promise<unknown>) => callback(tx),
      ),
    };
    const controller = new AdminMarketplaceController(
      prisma as unknown as PrismaService,
      { cancelOrder: jest.fn() } as unknown as MarketplaceService,
    );

    await expect(
      controller.processReturnAction('order-id', { action: 'APPROVE' }),
    ).rejects.toBeInstanceOf(BadRequestException);

    expect(tx.order.updateMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: expect.objectContaining({
          id: 'order-id',
          returnStatus: 'REQUESTED',
          refundStatus: { not: 'REFUNDED' },
        }),
      }),
    );
    expect(tx.product.update).not.toHaveBeenCalled();
    expect(tx.wallet.update).not.toHaveBeenCalled();
    expect(tx.walletTransaction.create).not.toHaveBeenCalled();
  });

  it('rejects skipping the order fulfillment state machine', async () => {
    const updateMany = jest.fn();
    const prisma = {
      order: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'order-id',
          status: OrderStatus.PENDING,
        }),
        updateMany,
      },
    };
    const controller = new AdminMarketplaceController(
      prisma as unknown as PrismaService,
      { cancelOrder: jest.fn() } as unknown as MarketplaceService,
    );

    await expect(
      controller.updateOrderStatus('order-id', { status: OrderStatus.SHIPPED }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(updateMany).not.toHaveBeenCalled();
  });
});
