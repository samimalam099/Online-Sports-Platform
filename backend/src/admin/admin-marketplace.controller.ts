import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Param,
  Body,
  Query,
  UseGuards,
  UseInterceptors,
  UploadedFile,
  NotFoundException,
  BadRequestException,
  ConflictException,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { extname, join } from 'path';
import * as fs from 'fs';
const multer = require('multer');
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import {
  Role,
  ProductStatus,
  OrderStatus,
  TransactionType,
  TransactionStatus,
  WalletTransactionCategory,
} from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { MarketplaceService } from '../marketplace/marketplace.service';

@Controller('admin/marketplace')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
export class AdminMarketplaceController {
  constructor(
    private readonly prisma: PrismaService,
    private readonly marketplaceService: MarketplaceService,
  ) {}

  @Get('stats')
  async getMarketplaceStats() {
    const [totalProducts, activeProducts, outOfStock, totalOrders, pendingReturns, revenueAgg] =
      await Promise.all([
        this.prisma.product.count(),
        this.prisma.product.count({ where: { status: ProductStatus.ACTIVE } }),
        this.prisma.product.count({ where: { stock: 0 } }),
        this.prisma.order.count(),
        this.prisma.order.count({ where: { returnStatus: 'REQUESTED' } }),
        this.prisma.order.aggregate({
          where: { paymentStatus: 'PAID' },
          _sum: { totalAmount: true },
        }),
      ]);

    return {
      data: {
        totalProducts,
        activeProducts,
        outOfStock,
        totalOrders,
        pendingReturns,
        totalRevenue: revenueAgg._sum.totalAmount || 0,
      },
    };
  }

  @Get('products')
  async getProducts(
    @Query('category') category?: string,
    @Query('status') status?: ProductStatus,
    @Query('search') search?: string,
    @Query('page') page = '1',
    @Query('limit') limit = '20',
  ) {
    const pageNum = parseInt(page, 10) || 1;
    const limitNum = parseInt(limit, 10) || 20;
    const skip = (pageNum - 1) * limitNum;

    const where: any = {};
    if (category) where.category = category;
    if (status) where.status = status;
    if (search) {
      where.OR = [
        { name: { contains: search } },
        { brand: { contains: search } },
        { sku: { contains: search } },
      ];
    }

    const [products, total] = await Promise.all([
      this.prisma.product.findMany({
        where,
        orderBy: { createdAt: 'desc' },
        skip,
        take: limitNum,
      }),
      this.prisma.product.count({ where }),
    ]);

    return {
      data: products,
      meta: {
        page: pageNum,
        limit: limitNum,
        total,
        totalPages: Math.ceil(total / limitNum),
      },
    };
  }

  @Post('upload')
  @UseInterceptors(
    FileInterceptor('file', {
      storage: multer.diskStorage({
        destination: (_req: any, _file: any, cb: any) => {
          const uploadDir = join(process.cwd(), 'uploads', 'products');
          if (!fs.existsSync(uploadDir)) {
            fs.mkdirSync(uploadDir, { recursive: true });
          }
          cb(null, uploadDir);
        },
        filename: (_req: any, file: any, cb: any) => {
          const uniqueSuffix = `${Date.now()}-${Math.round(Math.random() * 1e9)}`;
          const rawExt = extname(file.originalname).toLowerCase();
          const cleanExt = ['.jpg', '.jpeg', '.png', '.webp'].includes(rawExt) ? rawExt : '.jpg';
          cb(null, `product-${uniqueSuffix}${cleanExt}`);
        },
      }),
      fileFilter: (_req: any, file: any, cb: any) => {
        const allowedMimes = ['image/jpeg', 'image/png', 'image/webp', 'image/jpg'];
        const allowedExts = ['.jpg', '.jpeg', '.png', '.webp'];
        const ext = extname(file.originalname).toLowerCase();
        if (allowedMimes.includes(file.mimetype) && allowedExts.includes(ext)) {
          cb(null, true);
        } else {
          cb(new BadRequestException('Only valid image files (JPEG, PNG, WebP) are allowed'), false);
        }
      },
      limits: { fileSize: 10 * 1024 * 1024 },
    }),
  )
  uploadProductImage(@UploadedFile() file: any) {
    if (!file) {
      throw new BadRequestException('No image file provided');
    }
    return {
      url: `/uploads/products/${file.filename}`,
      filename: file.filename,
      message: 'Product image uploaded successfully',
    };
  }

  @Post('products')
  async createProduct(@Body() data: any) {
    const slug =
      data.slug ||
      (data.name || 'product')
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, '-')
        .replace(/(^-|-$)+/g, '') + `-${Date.now().toString().slice(-4)}`;

    const price = parseFloat(data.price) || 0;
    const originalPrice = data.originalPrice ? parseFloat(data.originalPrice) : price;
    const discountPercentage =
      data.discountPercentage ??
      (originalPrice > price ? Math.round(((originalPrice - price) / originalPrice) * 100) : 0);

    const product = await this.prisma.product.create({
      data: {
        name: data.name,
        slug,
        category: data.category || 'General',
        brand: data.brand || 'Playxera',
        sku: data.sku || `SKU-${Date.now().toString().slice(-6)}`,
        price,
        originalPrice,
        discountPercentage,
        stock: parseInt(data.stock, 10) || 0,
        imageUrl: data.imageUrl,
        images: data.images || (data.imageUrl ? [data.imageUrl] : []),
        description: data.description,
        specifications: data.specifications || {},
        variants: data.variants || [],
        warrantyMonths: parseInt(data.warrantyMonths, 10) || 6,
        returnWindowDays: parseInt(data.returnWindowDays, 10) || 7,
        isReturnable: data.isReturnable !== undefined ? Boolean(data.isReturnable) : true,
        sellerName: data.sellerName || 'Playxera Official',
        status: data.status || ProductStatus.ACTIVE,
      },
    });
    return { data: product };
  }

  @Patch('products/:id')
  async updateProduct(@Param('id') id: string, @Body() data: any) {
    const existing = await this.prisma.product.findUnique({ where: { id } });
    if (!existing) throw new NotFoundException('Product not found');

    const updateData: any = {};
    if (data.name !== undefined) updateData.name = data.name;
    if (data.category !== undefined) updateData.category = data.category;
    if (data.brand !== undefined) updateData.brand = data.brand;
    if (data.sku !== undefined) updateData.sku = data.sku;
    if (data.price !== undefined) updateData.price = parseFloat(data.price);
    if (data.originalPrice !== undefined) updateData.originalPrice = parseFloat(data.originalPrice);
    if (data.discountPercentage !== undefined) updateData.discountPercentage = parseInt(data.discountPercentage, 10);
    if (data.stock !== undefined) updateData.stock = parseInt(data.stock, 10);
    if (data.imageUrl !== undefined) updateData.imageUrl = data.imageUrl;
    if (data.images !== undefined) updateData.images = data.images;
    if (data.description !== undefined) updateData.description = data.description;
    if (data.specifications !== undefined) updateData.specifications = data.specifications;
    if (data.variants !== undefined) updateData.variants = data.variants;
    if (data.status !== undefined) updateData.status = data.status;
    if (data.isReturnable !== undefined) updateData.isReturnable = Boolean(data.isReturnable);

    const updated = await this.prisma.product.update({
      where: { id },
      data: updateData,
    });
    return { data: updated };
  }

  @Delete('products/:id')
  async deleteProduct(@Param('id') id: string) {
    if (!id || id === 'undefined' || id === 'null') {
      throw new BadRequestException('Invalid product ID');
    }

    const existing = await this.prisma.product.findUnique({ where: { id } });
    if (!existing) {
      throw new NotFoundException(`Product with ID '${id}' not found`);
    }

    try {
      const deleted = await this.prisma.product.delete({
        where: { id },
      });
      return { message: 'Product permanently removed', data: deleted };
    } catch (_) {
      const updated = await this.prisma.product.update({
        where: { id },
        data: { status: ProductStatus.INACTIVE },
      });
      return { message: 'Product set to inactive', data: updated };
    }
  }

  @Get('orders')
  async getOrders(
    @Query('status') status?: OrderStatus,
    @Query('search') search?: string,
    @Query('page') page = '1',
    @Query('limit') limit = '20',
  ) {
    const pageNum = parseInt(page, 10) || 1;
    const limitNum = parseInt(limit, 10) || 20;
    const skip = (pageNum - 1) * limitNum;

    const where: any = {};
    if (status) where.status = status;
    if (search) {
      where.OR = [
        { orderNumber: { contains: search } },
        { user: { name: { contains: search } } },
        { user: { email: { contains: search } } },
      ];
    }

    const [orders, total] = await Promise.all([
      this.prisma.order.findMany({
        where,
        include: {
          user: { select: { id: true, name: true, email: true, mobile: true } },
          items: { include: { product: true } },
        },
        orderBy: { createdAt: 'desc' },
        skip,
        take: limitNum,
      }),
      this.prisma.order.count({ where }),
    ]);

    return {
      data: orders,
      meta: {
        page: pageNum,
        limit: limitNum,
        total,
        totalPages: Math.ceil(total / limitNum),
      },
    };
  }

  @Get('orders/:id')
  async getOrderById(@Param('id') id: string) {
    const order = await this.prisma.order.findUnique({
      where: { id },
      include: {
        user: { select: { id: true, name: true, email: true, mobile: true } },
        items: { include: { product: true } },
      },
    });

    if (!order) throw new NotFoundException('Order not found');
    return { data: order };
  }

  @Patch('orders/:id/status')
  async updateOrderStatus(
    @Param('id') id: string,
    @Body()
    body: {
      status: OrderStatus;
      courierName?: string;
      trackingNumber?: string;
      estimatedDeliveryDate?: string;
    },
  ) {
    const order = await this.prisma.order.findUnique({ where: { id } });
    if (!order) throw new NotFoundException('Order not found');
    if (!Object.values(OrderStatus).includes(body.status)) {
      throw new BadRequestException('Invalid order status');
    }
    if (body.status === OrderStatus.CANCELLED) {
      throw new BadRequestException('Use the cancellation action so stock and eligible refunds are handled');
    }

    const transitions: Partial<Record<OrderStatus, OrderStatus[]>> = {
      [OrderStatus.PENDING]: [OrderStatus.CONFIRMED],
      [OrderStatus.CONFIRMED]: [OrderStatus.PROCESSING],
      [OrderStatus.PROCESSING]: [OrderStatus.PACKED],
      [OrderStatus.PACKED]: [OrderStatus.SHIPPED],
      [OrderStatus.SHIPPED]: [OrderStatus.OUT_FOR_DELIVERY],
      [OrderStatus.OUT_FOR_DELIVERY]: [OrderStatus.DELIVERED],
    };
    if (!transitions[order.status]?.includes(body.status)) {
      throw new BadRequestException(`Order cannot move from ${order.status} to ${body.status}`);
    }

    if (body.status === OrderStatus.SHIPPED && (!body.courierName?.trim() || !body.trackingNumber?.trim())) {
      throw new BadRequestException('Courier and tracking number are required before dispatch');
    }

    const updateData: any = { status: body.status };
    if (body.courierName) updateData.courierName = body.courierName.trim();
    if (body.trackingNumber) updateData.trackingNumber = body.trackingNumber.trim();
    if (body.estimatedDeliveryDate) {
      const estimatedDeliveryDate = new Date(body.estimatedDeliveryDate);
      if (!Number.isFinite(estimatedDeliveryDate.getTime())) {
        throw new BadRequestException('Invalid estimated delivery date');
      }
      updateData.estimatedDeliveryDate = estimatedDeliveryDate;
    }

    if (body.status === OrderStatus.DELIVERED) {
      updateData.deliveredAt = new Date();
      if (order.paymentMethod === 'COD') {
        updateData.paymentStatus = 'PAID';
      }
    }

    const result = await this.prisma.order.updateMany({
      where: { id, status: order.status },
      data: updateData,
    });
    if (result.count !== 1) throw new ConflictException('Order status changed; reload and retry');

    const updated = await this.prisma.order.findUnique({
      where: { id },
      include: { items: true },
    });
    return { data: updated, message: `Order status updated to ${body.status}` };
  }

  @Post('orders/:id/cancel')
  async cancelOrder(
    @Param('id') id: string,
    @Body() body: { reason?: string },
  ) {
    const order = await this.prisma.order.findUnique({
      where: { id },
      select: { id: true, userId: true, status: true },
    });
    if (!order) throw new NotFoundException('Order not found');
    const cancellableStatuses: OrderStatus[] = [
      OrderStatus.PENDING,
      OrderStatus.CONFIRMED,
      OrderStatus.PROCESSING,
      OrderStatus.PACKED,
    ];
    if (!cancellableStatuses.includes(order.status)) {
      throw new BadRequestException(`Order cannot be cancelled in ${order.status} status`);
    }
    return this.marketplaceService.cancelOrder(
      order.userId,
      order.id,
      body.reason?.trim() || 'Cancelled by administrator',
    );
  }

  @Patch('orders/:id/return-action')
  async processReturnAction(
    @Param('id') id: string,
    @Body() body: { action: 'APPROVE' | 'REJECT'; adminNote?: string },
  ) {
    if (body?.action !== 'APPROVE' && body?.action !== 'REJECT') {
      throw new BadRequestException('Action must be APPROVE or REJECT');
    }

    return await this.prisma.$transaction(async (tx) => {
      const order = await tx.order.findUnique({
        where: { id },
        include: { items: true },
      });

      if (!order) throw new NotFoundException('Order not found');
      if (
        order.status !== OrderStatus.RETURN_REQUESTED ||
        order.returnStatus !== 'REQUESTED'
      ) {
        throw new BadRequestException('Order has no pending return request');
      }

      if (body.action === 'REJECT') {
        const rejected = await tx.order.updateMany({
          where: {
            id,
            status: OrderStatus.RETURN_REQUESTED,
            returnStatus: 'REQUESTED',
          },
          data: {
            status: OrderStatus.DELIVERED,
            returnStatus: 'REJECTED',
          },
        });
        if (rejected.count !== 1) {
          throw new BadRequestException('Return request has already been processed');
        }
        return {
          data: await tx.order.findUnique({ where: { id } }),
          message: 'Return request rejected',
        };
      }

      if (order.paymentStatus !== 'PAID') {
        throw new BadRequestException('An unpaid order cannot be refunded');
      }

      const refundAmount = order.totalAmount;
      const approved = await tx.order.updateMany({
        where: {
          id,
          status: OrderStatus.RETURN_REQUESTED,
          returnStatus: 'REQUESTED',
          refundStatus: { not: 'REFUNDED' },
        },
        data: {
          status: OrderStatus.RETURNED,
          returnStatus: 'APPROVED',
          refundStatus: 'REFUNDED',
          refundAmount,
        },
      });
      if (approved.count !== 1) {
        throw new BadRequestException('Return request has already been processed');
      }

      for (const item of order.items) {
        const product = await tx.product.findUnique({
          where: { id: item.productId },
        });
        if (!product) {
          throw new NotFoundException(`Product '${item.productId}' not found`);
        }

        const variants = Array.isArray(product.variants)
          ? [...product.variants] as any[]
          : [];
        const variantIndex = item.variantId
          ? variants.findIndex((variant) => variant.id === item.variantId)
          : -1;
        if (variantIndex >= 0) {
          variants[variantIndex] = {
            ...variants[variantIndex],
            stock: Number(variants[variantIndex].stock || 0) + item.quantity,
          };
          await tx.product.update({
            where: { id: product.id },
            data: {
              stock: { increment: item.quantity },
              variants,
            },
          });
        } else {
          await tx.product.update({
            where: { id: product.id },
            data: { stock: { increment: item.quantity } },
          });
        }
      }

      let wallet = await tx.wallet.findUnique({ where: { userId: order.userId } });
      if (!wallet) {
        wallet = await tx.wallet.create({
          data: { userId: order.userId, balance: 0 },
        });
      }

      const updatedWallet = await tx.wallet.update({
        where: { id: wallet.id },
        data: {
          balance: { increment: refundAmount },
          totalRefunded: { increment: refundAmount },
        },
      });

      await tx.walletTransaction.create({
        data: {
          walletId: wallet.id,
          userId: order.userId,
          type: TransactionType.CREDIT,
          category: WalletTransactionCategory.REFUND,
          amount: refundAmount,
          amountPaise: Math.round(refundAmount * 100),
          balanceAfter: updatedWallet.balance,
          description: `Refund for approved return on order ${order.orderNumber}`,
          referenceType: 'MARKETPLACE_RETURN',
          referenceId: order.id,
          status: TransactionStatus.SUCCESS,
        },
      });

      return {
        data: await tx.order.findUnique({ where: { id } }),
        message: `Return approved. ₹${refundAmount} refunded to customer wallet and stock restored.`,
      };
    });
  }

  // ==========================================
  // 5. SELLER MANAGEMENT & VERIFICATION
  // ==========================================

  private static sellersStore: Map<string, any> = new Map([
    [
      'seller_playxera',
      {
        id: 'seller_playxera',
        businessName: 'Playxera Official Store',
        ownerName: 'Playxera Enterprise',
        email: 'store@playxera.com',
        phone: '+91 98765 43210',
        city: 'Bengaluru',
        state: 'Karnataka',
        status: 'VERIFIED',
        rating: 4.9,
        commissionRate: 2.0,
        createdAt: new Date('2026-01-01').toISOString(),
      },
    ],
    [
      'seller_sg',
      {
        id: 'seller_sg',
        businessName: 'SG Cricket Authorised Hub',
        ownerName: 'Sanspareils Greenlands',
        email: 'sales@sgcricket.in',
        phone: '+91 98110 54321',
        city: 'Meerut',
        state: 'Uttar Pradesh',
        status: 'VERIFIED',
        rating: 4.8,
        commissionRate: 3.5,
        createdAt: new Date('2026-02-15').toISOString(),
      },
    ],
    [
      'seller_yonex',
      {
        id: 'seller_yonex',
        businessName: 'Yonex Badminton Pro Shop',
        ownerName: 'Sunrise Sports India',
        email: 'yonex@sunrisesports.in',
        phone: '+91 98220 12345',
        city: 'New Delhi',
        state: 'Delhi',
        status: 'VERIFIED',
        rating: 4.9,
        commissionRate: 3.0,
        createdAt: new Date('2026-03-10').toISOString(),
      },
    ],
    [
      'seller_nivia',
      {
        id: 'seller_nivia',
        businessName: 'Nivia Sports Flagship',
        ownerName: 'Freewill Sports Pvt Ltd',
        email: 'orders@niviasports.com',
        phone: '+91 98330 67890',
        city: 'Jalandhar',
        state: 'Punjab',
        status: 'PENDING',
        rating: 4.7,
        commissionRate: 4.0,
        createdAt: new Date('2026-04-01').toISOString(),
      },
    ],
  ]);

  @Get('sellers')
  async getSellers(@Query('status') status?: string, @Query('search') search?: string) {
    const allSellers = Array.from(AdminMarketplaceController.sellersStore.values());

    const result = await Promise.all(
      allSellers.map(async (s) => {
        const [productsCount, activeCount] = await Promise.all([
          this.prisma.product.count({
            where: { OR: [{ sellerId: s.id }, { sellerName: { contains: s.businessName } }] },
          }),
          this.prisma.product.count({
            where: {
              OR: [{ sellerId: s.id }, { sellerName: { contains: s.businessName } }],
              status: ProductStatus.ACTIVE,
            },
          }),
        ]);

        return {
          ...s,
          productsCount,
          activeProductsCount: activeCount,
        };
      }),
    );

    let filtered = result;
    if (status && status !== 'ALL') {
      filtered = filtered.filter((s) => s.status === status);
    }
    if (search && search.trim()) {
      const q = search.toLowerCase();
      filtered = filtered.filter(
        (s) =>
          s.businessName.toLowerCase().includes(q) ||
          s.ownerName.toLowerCase().includes(q) ||
          s.city.toLowerCase().includes(q),
      );
    }

    return { data: filtered };
  }

  @Patch('sellers/:id/status')
  async updateSellerStatus(
    @Param('id') id: string,
    @Body() body: { status: 'VERIFIED' | 'PENDING' | 'REJECTED' | 'SUSPENDED'; reason?: string },
  ) {
    const seller = AdminMarketplaceController.sellersStore.get(id);
    if (!seller) throw new NotFoundException('Seller not found');

    seller.status = body.status;
    if (body.reason) seller.rejectionReason = body.reason;
    AdminMarketplaceController.sellersStore.set(id, seller);

    return {
      data: seller,
      message: `Seller status updated to ${body.status}`,
    };
  }

  @Post('sellers')
  async registerSeller(@Body() body: any) {
    const id = body.id || `seller_${Date.now().toString().slice(-6)}`;
    const newSeller = {
      id,
      businessName: body.businessName || 'New Sports Partner',
      ownerName: body.ownerName || 'Partner Owner',
      email: body.email || '',
      phone: body.phone || '',
      city: body.city || 'Bengaluru',
      state: body.state || 'Karnataka',
      status: body.status || 'VERIFIED',
      rating: 4.8,
      commissionRate: body.commissionRate ? parseFloat(body.commissionRate) : 3.0,
      createdAt: new Date().toISOString(),
    };

    AdminMarketplaceController.sellersStore.set(id, newSeller);
    return { data: newSeller, message: 'Seller onboarded successfully' };
  }
}
