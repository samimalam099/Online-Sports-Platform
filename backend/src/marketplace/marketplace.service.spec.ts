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
});
