import { BadRequestException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { MarketplaceService } from './marketplace.service';

describe('MarketplaceService order validation', () => {
  const user = { id: 'user-id' };

  it('rejects non-positive or fractional quantities before creating an order', async () => {
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue(user) },
      $transaction: jest.fn(),
    };
    const service = new MarketplaceService(prisma as unknown as PrismaService);

    await expect(
      service.createOrder('user-id', {
        items: [{ productId: 'product-id', quantity: 0 }],
        paymentMethod: 'COD',
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(prisma.$transaction).not.toHaveBeenCalled();
  });

  it('rejects a saved shipping address that does not belong to the customer', async () => {
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue(user) },
      userAddress: { findFirst: jest.fn().mockResolvedValue(null) },
      $transaction: jest.fn(),
    };
    const service = new MarketplaceService(prisma as unknown as PrismaService);

    await expect(
      service.createOrder('user-id', {
        items: [{ productId: 'product-id', quantity: 1 }],
        shippingAddressId: 'another-users-address',
        paymentMethod: 'COD',
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(prisma.userAddress.findFirst).toHaveBeenCalledWith({
      where: { id: 'another-users-address', userId: 'user-id' },
    });
    expect(prisma.$transaction).not.toHaveBeenCalled();
  });

  it('includes tax in the checkout amount the customer is asked to pay', async () => {
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue(user) },
      product: {
        findFirst: jest.fn().mockResolvedValue({
          id: 'product-id',
          name: 'Ball',
          status: 'ACTIVE',
          price: 1000,
          originalPrice: 1000,
          stock: 5,
          variants: [],
        }),
      },
      wallet: { findUnique: jest.fn().mockResolvedValue({ balance: 0 }) },
    };
    const service = new MarketplaceService(prisma as unknown as PrismaService);

    const result = await service.calculateCheckout('user-id', {
      items: [{ productId: 'product-id', quantity: 1 }],
    });

    expect(result.data).toMatchObject({
      subtotal: 1000,
      deliveryFee: 0,
      tax: 50,
      finalPayableAmount: 1050,
    });
  });

  it('does not substitute an unrelated active product for an unknown product ID', async () => {
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue(user) },
      product: { findFirst: jest.fn().mockResolvedValue(null) },
    };
    const service = new MarketplaceService(prisma as unknown as PrismaService);

    await expect(
      service.calculateCheckout('user-id', {
        items: [{ productId: 'prod_unknown', quantity: 1 }],
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(prisma.product.findFirst).toHaveBeenCalledTimes(1);
  });

  it('uses a conditional stock decrement and aborts when stock changed', async () => {
    const product = {
      id: 'product-id',
      name: 'Ball',
      status: 'ACTIVE',
      price: 100,
      originalPrice: 100,
      stock: 5,
      variants: [],
    };
    const updateMany = jest.fn().mockResolvedValue({ count: 0 });
    const tx = {
      product: {
        findFirst: jest.fn().mockResolvedValue(product),
        updateMany,
      },
      $queryRaw: jest.fn().mockResolvedValue([product]),
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue(user) },
      $transaction: jest.fn((callback) => callback(tx)),
    };
    const service = new MarketplaceService(prisma as unknown as PrismaService);

    await expect(
      service.createOrder('user-id', {
        items: [{ productId: 'product-id', quantity: 2 }],
        paymentMethod: 'COD',
        shippingAddress: {},
      }),
    ).rejects.toBeInstanceOf(BadRequestException);

    expect(updateMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: expect.objectContaining({ stock: { gte: 2 } }),
        data: { stock: { decrement: 2 } },
      }),
    );
  });

  it('rejects updateSellerOrderStatus when seller owns no item in the order', async () => {
    const prisma = {
      order: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'order-1',
          status: 'CONFIRMED',
          items: [{ product: { sellerId: 'other-seller' } }],
        }),
        update: jest.fn(),
      },
    };
    const service = new MarketplaceService(prisma as unknown as PrismaService);

    await expect(
      service.updateSellerOrderStatus('attacker-seller', 'order-1', {
        status: 'SHIPPED' as any,
      }),
    ).rejects.toThrow('You are not authorized to update fulfillment status for this order');
    expect(prisma.order.update).not.toHaveBeenCalled();
  });

  it('rejects invalid order state transition in updateSellerOrderStatus', async () => {
    const prisma = {
      order: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'order-1',
          status: 'CANCELLED',
          items: [{ product: { sellerId: 'seller-1' } }],
        }),
        update: jest.fn(),
      },
    };
    const service = new MarketplaceService(prisma as unknown as PrismaService);

    await expect(
      service.updateSellerOrderStatus('seller-1', 'order-1', {
        status: 'DELIVERED' as any,
      }),
    ).rejects.toThrow("Invalid order status transition from 'CANCELLED' to 'DELIVERED'");
    expect(prisma.order.update).not.toHaveBeenCalled();
  });

  it('prevents concurrent double-cancel in cancelOrder using atomic transition', async () => {
    const tx = {
      order: {
        findFirst: jest.fn().mockResolvedValue({
          id: 'order-1',
          userId: 'user-id',
          status: 'CONFIRMED',
          paymentMethod: 'WALLET',
          paymentStatus: 'PAID',
          walletAmountApplied: 500,
          totalAmount: 500,
          items: [{ productId: 'p1', quantity: 1 }],
        }),
        updateMany: jest.fn().mockResolvedValue({ count: 0 }),
      },
      wallet: { update: jest.fn() },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue(user) },
      $transaction: jest.fn((cb) => cb(tx)),
    };
    const service = new MarketplaceService(prisma as unknown as PrismaService);

    await expect(
      service.cancelOrder('user-id', 'order-1', 'Changed mind'),
    ).rejects.toThrow('Order has already been cancelled or updated');
    expect(tx.wallet.update).not.toHaveBeenCalled();
  });

  it('does not refund COD orders on cancellation', async () => {
    const tx = {
      order: {
        findFirst: jest.fn().mockResolvedValue({
          id: 'order-cod',
          orderNumber: 'ORD-COD-1',
          userId: 'user-id',
          status: 'CONFIRMED',
          paymentMethod: 'COD',
          paymentStatus: 'PENDING',
          walletAmountApplied: 0,
          totalAmount: 500,
          items: [{ productId: 'p1', quantity: 1 }],
        }),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
        update: jest.fn().mockResolvedValue({
          id: 'order-cod',
          status: 'CANCELLED',
          refundAmount: 0,
          refundStatus: 'NONE',
          items: [],
        }),
      },
      product: { update: jest.fn() },
      wallet: { update: jest.fn() },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue(user) },
      $transaction: jest.fn((cb) => cb(tx)),
    };
    const service = new MarketplaceService(prisma as unknown as PrismaService);

    const res = await service.cancelOrder('user-id', 'order-cod', 'Cancel COD');
    expect(tx.wallet.update).not.toHaveBeenCalled();
    expect(res.data.refundAmount).toBe(0);
    expect(res.data.refundStatus).toBe('NONE');
  });

  it('prevents one seller from marking a multi-seller order DELIVERED while another seller item is pending', async () => {
    const orderUpdate = jest.fn().mockResolvedValue({ id: 'order-ms', status: 'PROCESSING' });
    const itemUpdateMany = jest.fn().mockResolvedValue({ count: 1 });
    const prisma = {
      order: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'order-ms',
          status: 'CONFIRMED',
          paymentMethod: 'WALLET',
          items: [
            { id: 'item-a', sellerId: 'seller-a', fulfillmentStatus: 'SHIPPED', product: { sellerId: 'seller-a' } },
            { id: 'item-b', sellerId: 'seller-b', fulfillmentStatus: 'CONFIRMED', product: { sellerId: 'seller-b' } },
          ],
        }),
        update: orderUpdate,
      },
      orderItem: { updateMany: itemUpdateMany },
    };
    const service = new MarketplaceService(prisma as unknown as PrismaService);

    const res = await service.updateSellerOrderStatus('seller-a', 'order-ms', {
      status: 'DELIVERED' as any,
    });

    expect(itemUpdateMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { id: { in: ['item-a'] }, orderId: 'order-ms' },
        data: expect.objectContaining({ fulfillmentStatus: 'DELIVERED' }),
      }),
    );
    expect(orderUpdate).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({ status: 'PROCESSING' }),
      }),
    );
    expect(res.isMultiSeller).toBe(true);
  });

  it('tracks full refundAmount including gateway portion on mixed-payment order cancellation', async () => {
    const walletUpdate = jest.fn().mockResolvedValue({ id: 'w1', balance: 600 });
    const tx = {
      order: {
        findFirst: jest.fn().mockResolvedValue({
          id: 'order-mix',
          orderNumber: 'ORD-MIX-1',
          userId: 'user-id',
          status: 'CONFIRMED',
          paymentMethod: 'RAZORPAY',
          paymentStatus: 'PAID',
          walletAmountApplied: 500,
          totalAmount: 2000,
          items: [{ productId: 'p1', quantity: 1 }],
        }),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
        update: jest.fn().mockImplementation(({ data }) =>
          Promise.resolve({ id: 'order-mix', status: 'CANCELLED', ...data, items: [] }),
        ),
      },
      product: { update: jest.fn() },
      walletTransaction: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockResolvedValue({ id: 'txn-mix' }),
      },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({ id: 'w1', userId: 'user-id', balance: 100 }),
        update: walletUpdate,
      },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue(user) },
      $transaction: jest.fn((cb) => cb(tx)),
    };
    const service = new MarketplaceService(prisma as unknown as PrismaService);

    const res = await service.cancelOrder('user-id', 'order-mix', 'Cancel mixed');
    expect(walletUpdate).toHaveBeenCalledWith(
      expect.objectContaining({
        data: { balance: { increment: 500 }, totalRefunded: { increment: 500 } },
      }),
    );
    expect(res.data.refundAmount).toBe(2000);
    expect(res.data.refundStatus).toBe('GATEWAY_REFUND_PENDING');
  });

  it('verifies Razorpay payment signature/amount and confirms pending marketplace order', async () => {
    const orderUpdateMany = jest.fn().mockResolvedValue({ count: 1 });
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue(user) },
      order: {
        findFirst: jest.fn().mockResolvedValue({
          id: 'ord-gw-1',
          userId: 'user-id',
          status: 'PENDING',
          paymentMethod: 'RAZORPAY',
          paymentStatus: 'PENDING',
          gatewayOrderId: 'order_rzp_1',
          walletAmountApplied: 200,
          totalAmount: 1200,
          items: [],
        }),
        updateMany: orderUpdateMany,
        findUnique: jest.fn().mockResolvedValue({
          id: 'ord-gw-1',
          status: 'CONFIRMED',
          paymentStatus: 'PAID',
          gatewayPaymentId: 'pay_rzp_1',
        }),
      },
    };
    const walletStub = {
      verifyAndCaptureGatewayPayment: jest.fn().mockResolvedValue({
        paymentId: 'pay_rzp_1',
        status: 'captured',
        amountPaise: 100000,
      }),
    } as any;
    const service = new MarketplaceService(prisma as unknown as PrismaService, walletStub);

    const res = await service.verifyOrderPayment('user-id', 'ord-gw-1', {
      razorpayOrderId: 'order_rzp_1',
      razorpayPaymentId: 'pay_rzp_1',
      razorpaySignature: 'a'.repeat(64),
    });

    expect(walletStub.verifyAndCaptureGatewayPayment).toHaveBeenCalledWith({
      orderId: 'order_rzp_1',
      paymentId: 'pay_rzp_1',
      signature: 'a'.repeat(64),
      expectedAmountPaise: 100000,
    });
    expect(orderUpdateMany).toHaveBeenCalled();
    expect(res.data?.paymentStatus).toBe('PAID');
    expect(res.data?.status).toBe('CONFIRMED');
  });

  it('restores stock and refunds wallet portion when gateway payment fails', async () => {
    const prodUpdate = jest.fn().mockResolvedValue({});
    const walletUpdate = jest.fn().mockResolvedValue({ id: 'w1', balance: 400 });
    const tx = {
      order: {
        findFirst: jest.fn().mockResolvedValue({
          id: 'ord-fail-1',
          orderNumber: 'PLX-FAIL-1',
          userId: 'user-id',
          status: 'PENDING',
          paymentStatus: 'PENDING',
          walletAmountApplied: 300,
          items: [{ productId: 'p1', quantity: 2 }],
        }),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
        update: jest.fn().mockImplementation(({ data }) =>
          Promise.resolve({ id: 'ord-fail-1', status: 'CANCELLED', paymentStatus: 'FAILED', ...data, items: [] }),
        ),
      },
      product: { update: prodUpdate },
      walletTransaction: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockResolvedValue({ id: 'txn-r1' }),
      },
      wallet: {
        findUnique: jest.fn().mockResolvedValue({ id: 'w1', userId: 'user-id', balance: 100 }),
        update: walletUpdate,
      },
    };
    const prisma = {
      user: { findUnique: jest.fn().mockResolvedValue(user) },
      $transaction: jest.fn((cb) => cb(tx)),
    };
    const service = new MarketplaceService(prisma as unknown as PrismaService);

    const res = await service.markOrderPaymentFailed('user-id', 'ord-fail-1', 'User dismissed Razorpay');
    expect(prodUpdate).toHaveBeenCalledWith({
      where: { id: 'p1' },
      data: { stock: { increment: 2 } },
    });
    expect(walletUpdate).toHaveBeenCalled();
    expect(res.data?.refundStatus).toBe('REFUNDED');
  });

  it('credits seller wallet with 2% commission and proportional coupon discount on DELIVERED, never on unpaid orders', async () => {
    const creditSpy = jest.fn().mockResolvedValue({ id: 'txn-s1' });
    const prisma = {
      order: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'ord-settle-1',
          orderNumber: 'PLX-SET-1',
          status: 'SHIPPED',
          paymentMethod: 'RAZORPAY',
          paymentStatus: 'PAID',
          subtotal: 2000,
          couponDiscount: 200,
          items: [
            { id: 'i1', sellerId: 'seller-1', price: 1000, fulfillmentStatus: 'SHIPPED', product: { sellerId: 'seller-1' } },
            { id: 'i2', sellerId: 'seller-2', price: 1000, fulfillmentStatus: 'CONFIRMED', product: { sellerId: 'seller-2' } },
          ],
        }),
        update: jest.fn().mockResolvedValue({ id: 'ord-settle-1', status: 'PROCESSING' }),
      },
      orderItem: { updateMany: jest.fn().mockResolvedValue({ count: 1 }) },
    };
    const walletStub = { creditMarketplaceSellerEarnings: creditSpy } as any;
    const service = new MarketplaceService(prisma as unknown as PrismaService, walletStub);

    await service.updateSellerOrderStatus('seller-1', 'ord-settle-1', { status: 'DELIVERED' as any });
    // seller-1 subtotal 1000 (50% of 2000) -> 50% of 200 coupon = 100 -> taxable 900 -> 2% fee (18) -> net 882 (88200 paise)
    expect(creditSpy).toHaveBeenCalledWith(
      prisma,
      expect.objectContaining({
        sellerId: 'seller-1',
        orderId: 'ord-settle-1',
        amountPaise: 88200,
      }),
    );

    // Unpaid non-COD order must NEVER credit seller
    creditSpy.mockClear();
    prisma.order.findUnique.mockResolvedValueOnce({
      id: 'ord-unpaid',
      orderNumber: 'PLX-UNP',
      status: 'SHIPPED',
      paymentMethod: 'RAZORPAY',
      paymentStatus: 'PENDING',
      subtotal: 1000,
      couponDiscount: 0,
      items: [{ id: 'i3', sellerId: 'seller-1', price: 1000, fulfillmentStatus: 'SHIPPED', product: { sellerId: 'seller-1' } }],
    });
    await service.updateSellerOrderStatus('seller-1', 'ord-unpaid', { status: 'DELIVERED' as any });
    expect(creditSpy).not.toHaveBeenCalled();
  });
});
