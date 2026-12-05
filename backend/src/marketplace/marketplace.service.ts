import {
  Injectable,
  NotFoundException,
  BadRequestException,
  ConflictException,
  ForbiddenException,
  UnauthorizedException,
  ServiceUnavailableException,
  Optional,
  Logger,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { WalletService } from '../wallet/wallet.service';
import {
  ProductStatus,
  OrderStatus,
  TransactionType,
  TransactionStatus,
  WalletTransactionCategory,
} from '@prisma/client';
import type { Product } from '@prisma/client';

@Injectable()
export class MarketplaceService {
  private readonly logger = new Logger(MarketplaceService.name);

  constructor(
    private readonly prisma: PrismaService,
    @Optional() private readonly walletService?: WalletService,
  ) {}

  public async resolveValidUserId(userId?: string): Promise<string> {
    if (
      !userId ||
      userId === 'system-user-id' ||
      userId === 'current_user' ||
      userId === 'guest'
    ) {
      throw new UnauthorizedException('Valid authenticated user is required');
    }
    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!user) {
      throw new UnauthorizedException('Authenticated user not found');
    }
    return user.id;
  }

  // ==========================================
  // 1. PRODUCTS & CATEGORIES
  // ==========================================

  async getProducts(params: {
    category?: string;
    search?: string;
    brand?: string;
    minPrice?: number;
    maxPrice?: number;
    minRating?: number;
    inStock?: boolean;
    sortBy?: string;
    page?: number;
    limit?: number;
  }) {
    const pageNum = Math.max(1, params.page || 1);
    const limitNum = Math.max(1, params.limit || 20);
    const skip = (pageNum - 1) * limitNum;

    const where: any = { status: ProductStatus.ACTIVE };

    if (params.category && params.category.toLowerCase() !== 'all') {
      where.category = { contains: params.category };
    }

    if (params.brand && params.brand.toLowerCase() !== 'all') {
      where.brand = { equals: params.brand };
    }

    if (params.minPrice !== undefined || params.maxPrice !== undefined) {
      where.price = {};
      if (params.minPrice !== undefined) where.price.gte = Number(params.minPrice);
      if (params.maxPrice !== undefined) where.price.lte = Number(params.maxPrice);
    }

    if (params.minRating !== undefined) {
      where.rating = { gte: Number(params.minRating) };
    }

    if (params.inStock === true) {
      where.stock = { gt: 0 };
    }

    if (params.search) {
      where.OR = [
        { name: { contains: params.search } },
        { description: { contains: params.search } },
        { brand: { contains: params.search } },
        { category: { contains: params.search } },
      ];
    }

    let orderBy: any = { createdAt: 'desc' };
    if (params.sortBy === 'price_asc') {
      orderBy = { price: 'asc' };
    } else if (params.sortBy === 'price_desc') {
      orderBy = { price: 'desc' };
    } else if (params.sortBy === 'rating') {
      orderBy = { rating: 'desc' };
    } else if (params.sortBy === 'popularity') {
      orderBy = { reviewCount: 'desc' };
    }

    const [products, total] = await Promise.all([
      this.prisma.product.findMany({
        where,
        orderBy,
        skip,
        take: limitNum,
        include: {
          reviews: {
            take: 3,
            orderBy: { createdAt: 'desc' },
          },
        },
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

  async getProductById(id: string) {
    if (!id || id === 'undefined' || id === 'null') {
      throw new BadRequestException('Invalid product ID');
    }

    let product = await this.prisma.product.findFirst({
      where: {
        OR: [{ id }, { slug: id }, { sku: id }],
      },
      include: {
        reviews: {
          orderBy: { createdAt: 'desc' },
          take: 20,
        },
      },
    });

    // Fallback: If legacy mock ID like 'prod_cricket_1' or 'prod_football_1', find matching category or first active product
    if (!product && typeof id === 'string' && id.startsWith('prod_')) {
      const parts = id.split('_');
      const categoryHint = parts.length > 1 ? parts[1] : '';
      product = await this.prisma.product.findFirst({
        where: {
          OR: [
            { category: { contains: categoryHint } },
            { name: { contains: categoryHint } },
            { status: ProductStatus.ACTIVE },
          ],
        },
        include: {
          reviews: {
            orderBy: { createdAt: 'desc' },
            take: 20,
          },
        },
      });
    }

    if (!product) {
      // Fallback to first available active product
      product = await this.prisma.product.findFirst({
        where: { status: ProductStatus.ACTIVE },
        include: {
          reviews: {
            orderBy: { createdAt: 'desc' },
            take: 20,
          },
        },
      });
    }

    if (!product) {
      throw new NotFoundException(`Product with ID '${id}' not found`);
    }

    return { data: product };
  }

  async getCategories() {
    const products = await this.prisma.product.findMany({
      where: { status: ProductStatus.ACTIVE },
      select: { category: true },
    });

    const categoryMap: Record<string, number> = {};
    for (const p of products) {
      categoryMap[p.category] = (categoryMap[p.category] || 0) + 1;
    }

    const defaultIcons: Record<string, string> = {
      Cricket: 'sports_cricket',
      Football: 'sports_soccer',
      'Tennis & Racquet': 'sports_tennis',
      Footwear: 'hiking',
      Sportswear: 'dry_cleaning',
      'Fitness & Gym': 'fitness_center',
      'Bags & Accessories': 'backpack',
      'Protective Gear': 'security',
    };

    const categories = Object.keys(categoryMap).map((cat) => ({
      id: cat.toLowerCase().replace(/[^a-z0-9]/g, '_'),
      name: cat,
      itemCount: categoryMap[cat],
      icon: defaultIcons[cat] || 'sports',
    }));

    return { data: categories };
  }

  async getBrands() {
    const products = await this.prisma.product.findMany({
      where: { status: ProductStatus.ACTIVE },
      select: { brand: true, category: true },
    });

    const brandMap: Record<string, { count: number; sports: Set<string> }> = {};
    for (const p of products) {
      if (!p.brand) continue;
      if (!brandMap[p.brand]) {
        brandMap[p.brand] = { count: 0, sports: new Set() };
      }
      brandMap[p.brand].count++;
      if (p.category) brandMap[p.brand].sports.add(p.category);
    }

    const brands = Object.keys(brandMap).map((b) => ({
      id: b.toLowerCase().replace(/[^a-z0-9]/g, '_'),
      name: b,
      slug: b.toLowerCase().replace(/[^a-z0-9]/g, '-'),
      productCount: brandMap[b].count,
      sports: Array.from(brandMap[b].sports),
    }));

    return { data: brands };
  }

  // ==========================================
  // 2. PINCODE & DELIVERY CHECKER
  // ==========================================

  checkPincode(postalCode: string) {
    const cleanCode = (postalCode || '').trim();
    const isValid = /^[1-9][0-9]{5}$/.test(cleanCode);

    if (!isValid) {
      return {
        serviceable: false,
        postalCode: cleanCode,
        message: 'Please enter a valid 6-digit Indian PIN code (e.g. 110001, 400001).',
      };
    }

    const deliveryDays = 3 + (parseInt(cleanCode[cleanCode.length - 1], 10) % 3);
    const estimatedDate = new Date();
    estimatedDate.setDate(estimatedDate.getDate() + deliveryDays);

    return {
      serviceable: true,
      postalCode: cleanCode,
      estimatedDays: deliveryDays,
      estimatedDeliveryDate: estimatedDate.toISOString(),
      deliveryFee: 49,
      freeDeliveryThreshold: 999,
      isExpressAvailable: true,
      message: `Fast delivery to ${cleanCode} in ${deliveryDays} business days. Free delivery on orders above ₹999.`,
    };
  }

  // ==========================================
  // 3. CART MANAGEMENT (DATABASE-PERSISTENT)
  // ==========================================

  async getCart(rawUserId: string) {
    const userId = await this.resolveValidUserId(rawUserId);

    const cartItems = await this.prisma.cartItem.findMany({
      where: { userId },
      include: {
        product: true,
      },
      orderBy: { createdAt: 'desc' },
    });

    let subtotal = 0;
    let originalSubtotal = 0;

    const formattedItems = cartItems.map((ci) => {
      const p = ci.product;
      let unitPrice = p.price;
      let variantName = 'Standard';
      let availableStock = p.stock;

      // Check variant if applicable
      if (ci.variantId && Array.isArray(p.variants)) {
        const variant = (p.variants as any[]).find((v: any) => v.id === ci.variantId);
        if (variant) {
          unitPrice = variant.price || p.price;
          variantName = variant.name || 'Variant';
          availableStock = variant.stock ?? p.stock;
        }
      }

      const itemTotal = unitPrice * ci.quantity;
      const originalTotal = (p.originalPrice || unitPrice) * ci.quantity;
      subtotal += itemTotal;
      originalSubtotal += originalTotal;

      return {
        id: ci.id,
        productId: p.id,
        variantId: ci.variantId,
        variantName,
        quantity: ci.quantity,
        unitPrice,
        originalPrice: p.originalPrice || unitPrice,
        itemTotal,
        inStock: availableStock >= ci.quantity,
        availableStock,
        product: {
          id: p.id,
          name: p.name,
          brand: p.brand,
          imageUrl: p.imageUrl,
          category: p.category,
          price: p.price,
          originalPrice: p.originalPrice,
          discountPercentage: p.discountPercentage,
          stock: p.stock,
          status: p.status,
        },
      };
    });

    const deliveryFee = subtotal >= 999 || subtotal === 0 ? 0 : 49;
    const savings = Math.max(0, originalSubtotal - subtotal);
    const total = subtotal + deliveryFee;

    return {
      data: {
        items: formattedItems,
        itemCount: formattedItems.reduce((acc, i) => acc + i.quantity, 0),
        subtotal,
        originalSubtotal,
        savings,
        deliveryFee,
        total,
      },
    };
  }

  async addToCart(
    rawUserId: string,
    dto: { productId: string; variantId?: string; quantity?: number },
  ) {
    const userId = await this.resolveValidUserId(rawUserId);
    const quantity = Math.max(1, dto.quantity || 1);

    const product = await this.prisma.product.findUnique({
      where: { id: dto.productId },
    });

    if (!product || product.status !== ProductStatus.ACTIVE) {
      throw new BadRequestException('Product is not available for purchase');
    }

    let availableStock = product.stock;
    if (dto.variantId && Array.isArray(product.variants)) {
      const variant = (product.variants as any[]).find((v: any) => v.id === dto.variantId);
      if (variant) {
        availableStock = variant.stock ?? product.stock;
      }
    }

    if (availableStock < quantity) {
      throw new BadRequestException(`Only ${availableStock} items in stock`);
    }

    // Find existing cart item
    const existing = await this.prisma.cartItem.findFirst({
      where: {
        userId,
        productId: dto.productId,
        variantId: dto.variantId || null,
      },
    });

    if (existing) {
      const newQty = existing.quantity + quantity;
      if (availableStock < newQty) {
        throw new BadRequestException(`Cannot add more. Available stock limit reached (${availableStock})`);
      }
      await this.prisma.cartItem.update({
        where: { id: existing.id },
        data: { quantity: newQty },
      });
    } else {
      await this.prisma.cartItem.create({
        data: {
          userId,
          productId: dto.productId,
          variantId: dto.variantId || null,
          quantity,
        },
      });
    }

    return this.getCart(userId);
  }

  async updateCartQuantity(
    rawUserId: string,
    cartItemId: string,
    quantity: number,
  ) {
    const userId = await this.resolveValidUserId(rawUserId);

    if (quantity <= 0) {
      return this.removeFromCart(userId, cartItemId);
    }

    const item = await this.prisma.cartItem.findUnique({
      where: { id: cartItemId },
      include: { product: true },
    });

    if (!item || item.userId !== userId) {
      throw new NotFoundException('Cart item not found');
    }

    let availableStock = item.product.stock;
    if (item.variantId && Array.isArray(item.product.variants)) {
      const variant = (item.product.variants as any[]).find((v: any) => v.id === item.variantId);
      if (variant) {
        availableStock = variant.stock ?? item.product.stock;
      }
    }

    if (availableStock < quantity) {
      throw new BadRequestException(`Only ${availableStock} items in stock`);
    }

    await this.prisma.cartItem.update({
      where: { id: cartItemId },
      data: { quantity },
    });

    return this.getCart(userId);
  }

  async removeFromCart(rawUserId: string, cartItemId: string) {
    const userId = await this.resolveValidUserId(rawUserId);

    await this.prisma.cartItem.deleteMany({
      where: { id: cartItemId, userId },
    });

    return this.getCart(userId);
  }

  async clearCart(rawUserId: string) {
    const userId = await this.resolveValidUserId(rawUserId);

    await this.prisma.cartItem.deleteMany({
      where: { userId },
    });

    return { message: 'Cart cleared successfully', data: [] };
  }

  // ==========================================
  // 4. WISHLIST MANAGEMENT
  // ==========================================

  async getWishlist(rawUserId: string) {
    const userId = await this.resolveValidUserId(rawUserId);

    const wishlist = await this.prisma.wishlistItem.findMany({
      where: { userId },
      include: { product: true },
      orderBy: { createdAt: 'desc' },
    });

    return {
      data: wishlist.map((item) => ({
        id: item.id,
        productId: item.productId,
        product: item.product,
        createdAt: item.createdAt,
      })),
    };
  }

  async addToWishlist(rawUserId: string, productId: string) {
    const userId = await this.resolveValidUserId(rawUserId);

    const product = await this.prisma.product.findUnique({ where: { id: productId } });
    if (!product) throw new NotFoundException('Product not found');

    const existing = await this.prisma.wishlistItem.findFirst({
      where: { userId, productId },
    });

    if (!existing) {
      await this.prisma.wishlistItem.create({
        data: { userId, productId },
      });
    }

    return this.getWishlist(userId);
  }

  async removeFromWishlist(rawUserId: string, productId: string) {
    const userId = await this.resolveValidUserId(rawUserId);

    await this.prisma.wishlistItem.deleteMany({
      where: { userId, productId },
    });

    return this.getWishlist(userId);
  }

  // ==========================================
  // 5. USER ADDRESSES
  // ==========================================

  async getAddresses(rawUserId: string) {
    const userId = await this.resolveValidUserId(rawUserId);

    const addresses = await this.prisma.userAddress.findMany({
      where: { userId },
      orderBy: [{ isDefault: 'desc' }, { createdAt: 'desc' }],
    });

    return { data: addresses };
  }

  async addAddress(rawUserId: string, data: any) {
    const userId = await this.resolveValidUserId(rawUserId);

    if (data.isDefault) {
      await this.prisma.userAddress.updateMany({
        where: { userId },
        data: { isDefault: false },
      });
    }

    const count = await this.prisma.userAddress.count({ where: { userId } });
    const isFirst = count === 0;

    const address = await this.prisma.userAddress.create({
      data: {
        userId,
        name: data.name,
        phone: data.phone,
        addressLine1: data.addressLine1 || data.address,
        addressLine2: data.addressLine2,
        landmark: data.landmark,
        city: data.city,
        district: data.district,
        state: data.state,
        postalCode: data.postalCode || data.pinCode,
        country: data.country || 'India',
        isDefault: data.isDefault || isFirst,
        addressType: data.addressType || 'HOME',
      },
    });

    return { data: address };
  }

  async updateAddress(rawUserId: string, addressId: string, data: any) {
    const userId = await this.resolveValidUserId(rawUserId);

    const existing = await this.prisma.userAddress.findFirst({
      where: { id: addressId, userId },
    });
    if (!existing) {
      throw new NotFoundException('Address not found');
    }

    if (data.isDefault) {
      await this.prisma.userAddress.updateMany({
        where: { userId },
        data: { isDefault: false },
      });
    }

    const address = await this.prisma.userAddress.update({
      where: { id: existing.id },
      data: {
        name: data.name,
        phone: data.phone,
        addressLine1: data.addressLine1 || data.address,
        addressLine2: data.addressLine2,
        landmark: data.landmark,
        city: data.city,
        district: data.district,
        state: data.state,
        postalCode: data.postalCode || data.pinCode,
        isDefault: data.isDefault,
        addressType: data.addressType,
      },
    });

    return { data: address };
  }

  async deleteAddress(rawUserId: string, addressId: string) {
    const userId = await this.resolveValidUserId(rawUserId);

    await this.prisma.userAddress.deleteMany({
      where: { id: addressId, userId },
    });

    return { message: 'Address removed successfully' };
  }

  // ==========================================
  // 6. CHECKOUT CALCULATION (STRICT SERVER-SIDE)
  // ==========================================

  private calculateCouponDiscount(couponCode: string | undefined, subtotal: number): number {
    if (!couponCode) return 0;

    switch (couponCode.trim().toUpperCase()) {
      case 'PLAY10':
        return Math.min(500, Math.round(subtotal * 0.1));
      case 'PLAYXERA':
        if (subtotal < 999) {
          throw new BadRequestException('Coupon PLAYXERA requires a subtotal of at least ₹999');
        }
        return 100;
      case 'FIRSTSPORTS':
        return Math.min(300, Math.round(subtotal * 0.15));
      default:
        throw new BadRequestException(
          `Coupon code '${couponCode.trim().toUpperCase()}' is invalid or expired`,
        );
    }
  }

  async calculateCheckout(
    rawUserId: string,
    dto: {
      items: Array<{ productId: string; variantId?: string; quantity: number }>;
      postalCode?: string;
      couponCode?: string;
      useWallet?: boolean;
    },
  ) {
    const userId = await this.resolveValidUserId(rawUserId);

    if (!dto.items || dto.items.length === 0) {
      throw new BadRequestException('Checkout requires at least one item');
    }
    if (dto.items.some((item) => !item || !Number.isSafeInteger(item.quantity) || item.quantity <= 0)) {
      throw new BadRequestException('Each checkout item must have a positive integer quantity');
    }

    let subtotal = 0;
    let originalSubtotal = 0;
    const validatedItems: any[] = [];

    for (const reqItem of dto.items) {
      const prodId = reqItem.productId || (reqItem as any).id || (reqItem as any).product?.id;
      if (!prodId || prodId === 'undefined' || prodId === 'null') {
        throw new BadRequestException('Each checkout item must have a valid productId');
      }

      let product = await this.prisma.product.findFirst({
        where: {
          OR: [{ id: prodId }, { slug: prodId }, { sku: prodId }],
        },
      });

      if (!product || product.status !== ProductStatus.ACTIVE) {
        throw new BadRequestException(`Product '${product?.name || prodId}' is not available`);
      }

      let unitPrice = product.price;
      let variantName = 'Standard';
      let availableStock = product.stock;

      if (reqItem.variantId && Array.isArray(product.variants)) {
        const variant = (product.variants as any[]).find((v: any) => v.id === reqItem.variantId);
        if (!variant) {
          throw new BadRequestException(`Variant '${reqItem.variantId}' is not available`);
        }
        unitPrice = variant.price || product.price;
        variantName = variant.name || 'Variant';
        availableStock = variant.stock ?? product.stock;
      }

      if (availableStock < reqItem.quantity) {
        throw new BadRequestException(
          `Insufficient stock for '${product.name}' (${variantName}). Only ${availableStock} available.`,
        );
      }

      const itemTotal = unitPrice * reqItem.quantity;
      const originalItemTotal = (product.originalPrice || unitPrice) * reqItem.quantity;

      subtotal += itemTotal;
      originalSubtotal += originalItemTotal;

      validatedItems.push({
        productId: product.id,
        variantId: reqItem.variantId,
        productName: product.name,
        variantName,
        productImage: product.imageUrl,
        quantity: reqItem.quantity,
        unitPrice,
        price: itemTotal,
      });
    }

    const deliveryFee = subtotal >= 999 ? 0 : 49;
    const tax = Math.round(subtotal * 0.05); // 5% GST included/indicated

    const couponDiscount = this.calculateCouponDiscount(dto.couponCode, subtotal);

    const totalBeforeWallet = Math.max(0, subtotal + deliveryFee + tax - couponDiscount);

    // Fetch user wallet
    const wallet = await this.prisma.wallet.findUnique({ where: { userId } });
    const walletBalance = wallet ? wallet.balance : 0;

    let walletAmountApplied = 0;
    if (dto.useWallet && walletBalance > 0) {
      walletAmountApplied = Math.min(walletBalance, totalBeforeWallet);
    }

    const finalPayableAmount = Math.max(0, totalBeforeWallet - walletAmountApplied);

    return {
      data: {
        items: validatedItems,
        subtotal,
        originalSubtotal,
        discount: originalSubtotal - subtotal,
        deliveryFee,
        tax,
        couponCode: dto.couponCode,
        couponDiscount,
        walletBalance,
        walletAmountApplied,
        finalPayableAmount,
      },
    };
  }

  // ==========================================
  // 7. ORDER PLACEMENT (TRANSACTIONAL & ATOMIC)
  // ==========================================

  async createOrder(
    rawUserId: string,
    dto: {
      items: Array<{ productId: string; variantId?: string; quantity: number }>;
      shippingAddressId?: string;
      shippingAddress?: any;
      paymentMethod: string;
      couponCode?: string;
      useWallet?: boolean;
    },
  ) {
    const userId = await this.resolveValidUserId(rawUserId);

    if (!dto.items || dto.items.length === 0) {
      throw new BadRequestException('Order requires at least one product');
    }
    if (dto.items.some((item) => !item || !Number.isSafeInteger(item.quantity) || item.quantity <= 0)) {
      throw new BadRequestException('Each order item must have a positive integer quantity');
    }

    const rawMethod = (dto.paymentMethod || 'WALLET').trim().toUpperCase();
    const paymentMethod = ['UPI', 'CARD', 'ONLINE', 'RAZORPAY'].includes(rawMethod)
      ? 'RAZORPAY'
      : rawMethod;
    if (!['WALLET', 'COD', 'RAZORPAY'].includes(paymentMethod)) {
      throw new BadRequestException('This payment method is not currently available');
    }

    // Resolve address
    let resolvedAddress = dto.shippingAddress;
    if (dto.shippingAddressId) {
      const saved = await this.prisma.userAddress.findFirst({
        where: { id: dto.shippingAddressId, userId },
      });
      if (!saved) {
        throw new BadRequestException('Shipping address was not found for this account');
      }
      resolvedAddress = saved;
    }
    if (!resolvedAddress) {
      const defaultAddr = await this.prisma.userAddress.findFirst({
        where: { userId },
        orderBy: [{ isDefault: 'desc' }, { createdAt: 'desc' }],
      });
      resolvedAddress = defaultAddr;
    }

    if (!resolvedAddress) {
      throw new BadRequestException('A valid shipping address is required');
    }

    const txResult: any = await this.prisma.$transaction(async (tx) => {
      // 1. Validate items and stock
      let subtotal = 0;
      let originalSubtotal = 0;
      const orderItemsData: any[] = [];

      for (const item of dto.items) {
        const prodId = item.productId || (item as any).id || (item as any).product?.id;
        if (!prodId || prodId === 'undefined' || prodId === 'null') {
          throw new BadRequestException('Each order item must have a valid productId');
        }

        let product = await tx.product.findFirst({
          where: {
            OR: [{ id: prodId }, { slug: prodId }, { sku: prodId }],
          },
        });

        if (!product) {
          throw new BadRequestException(`Product '${prodId}' is currently unavailable.`);
        }

        const lockedProducts = await tx.$queryRaw<Product[]>`
          SELECT * FROM products WHERE id = ${product.id} FOR UPDATE
        `;
        product = lockedProducts[0] ?? null;
        if (!product || product.status !== ProductStatus.ACTIVE) {
          throw new BadRequestException(`Product '${product?.name || prodId}' is currently unavailable.`);
        }

        let unitPrice = product.price;
        let variantName = 'Standard';
        let availableStock = product.stock;

        // Variant validation
        if (item.variantId && Array.isArray(product.variants)) {
          const variants = product.variants as any[];
          const variantIndex = variants.findIndex((v: any) => v.id === item.variantId);
          if (variantIndex !== -1) {
            const variant = variants[variantIndex];
            unitPrice = variant.price || product.price;
            variantName = variant.name || 'Variant';
            availableStock = variant.stock ?? product.stock;

            if (availableStock < item.quantity) {
              throw new BadRequestException(`Not enough stock for variant '${variantName}'. Available: ${availableStock}`);
            }

            // Decrement variant stock
            variants[variantIndex].stock = Math.max(0, availableStock - item.quantity);
            const inventoryUpdate = await tx.product.updateMany({
              where: {
                id: product.id,
                status: ProductStatus.ACTIVE,
                stock: { gte: item.quantity },
              },
              data: {
                variants,
                stock: { decrement: item.quantity },
              },
            });
            if (inventoryUpdate.count !== 1) {
              throw new BadRequestException(
                `Not enough stock for variant '${variantName}'. Available: ${availableStock}`,
              );
            }
          } else {
            throw new BadRequestException(`Variant '${item.variantId}' is not available`);
          }
        } else if (item.variantId) {
          throw new BadRequestException(`Variant '${item.variantId}' is not available`);
        } else {
          if (product.stock < item.quantity) {
            throw new BadRequestException(`Insufficient stock for '${product.name}'. Available: ${product.stock}`);
          }
          const inventoryUpdate = await tx.product.updateMany({
            where: {
              id: product.id,
              status: ProductStatus.ACTIVE,
              stock: { gte: item.quantity },
            },
            data: { stock: { decrement: item.quantity } },
          });
          if (inventoryUpdate.count !== 1) {
            throw new BadRequestException(
              `Insufficient stock for '${product.name}'. Available: ${product.stock}`,
            );
          }
        }

        const itemTotal = unitPrice * item.quantity;
        subtotal += itemTotal;
        originalSubtotal += (product.originalPrice || unitPrice) * item.quantity;

        orderItemsData.push({
          productId: product.id,
          variantId: item.variantId || null,
          variantName,
          productName: product.name,
          productImage: product.imageUrl,
          quantity: item.quantity,
          unitPrice,
          price: itemTotal,
        });
      }

      // 2. Compute final amounts
      const deliveryFee = subtotal >= 999 ? 0 : 49;
      const tax = Math.round(subtotal * 0.05);

      const couponDiscount = this.calculateCouponDiscount(dto.couponCode, subtotal);

      const totalBeforeWalletPaise = Math.max(
        0,
        Math.round((subtotal + deliveryFee + tax - couponDiscount) * 100),
      );
      const totalBeforeWallet = totalBeforeWalletPaise / 100;
      let walletAmountApplied = 0;
      let walletTransactionId: string | null = null;

      const orderNumber = `PLX-${Date.now().toString().slice(-6)}-${Math.floor(1000 + Math.random() * 9000)}`;

      if (paymentMethod === 'WALLET' || dto.useWallet) {
        let wallet = await tx.wallet.findUnique({ where: { userId } });
        if (!wallet) {
          wallet = await tx.wallet.create({
            data: { userId, balance: 0 },
          });
        }

        const walletBalancePaise = Math.max(0, Math.round(wallet.balance * 100));
        const neededPaise =
          paymentMethod === 'WALLET'
            ? totalBeforeWalletPaise
            : Math.min(walletBalancePaise, totalBeforeWalletPaise);
        const needed = neededPaise / 100;
        if (walletBalancePaise < neededPaise && paymentMethod === 'WALLET') {
          const shortfall = (neededPaise - walletBalancePaise) / 100;
          throw new BadRequestException(
            `Insufficient wallet balance (₹${wallet.balance.toFixed(2)}). Need ₹${needed.toFixed(2)}. Shortfall: ₹${shortfall.toFixed(2)}.`,
          );
        }

        if (neededPaise > 0) {
          walletAmountApplied = needed;
          const walletUpdate = await tx.wallet.updateMany({
            where: { id: wallet.id, balance: { gte: walletAmountApplied } },
            data: {
              balance: { decrement: walletAmountApplied },
              totalSpent: { increment: walletAmountApplied },
            },
          });
          if (walletUpdate.count !== 1) {
            throw new BadRequestException('Wallet balance changed during checkout; please retry');
          }
          const updatedWallet = await tx.wallet.findUnique({
            where: { id: wallet.id },
          });
          if (!updatedWallet) {
            throw new NotFoundException('Wallet not found during checkout');
          }

          // Create transaction record
          const walletTransaction = await tx.walletTransaction.create({
            data: {
              walletId: wallet.id,
              userId,
              type: TransactionType.DEBIT,
              category: WalletTransactionCategory.MARKETPLACE_PAYMENT,
              amount: walletAmountApplied,
              amountPaise: neededPaise,
              balanceAfter: updatedWallet.balance,
              description: `Payment for Playxera Sports Order #${orderNumber} (${orderItemsData.length} items)`,
              referenceType: 'MARKETPLACE_ORDER',
              referenceId: orderNumber,
              status: TransactionStatus.SUCCESS,
            },
          });
          walletTransactionId = walletTransaction.id;
        }
      }

      const finalPayablePaise = Math.max(
        0,
        totalBeforeWalletPaise - Math.round(walletAmountApplied * 100),
      );
      const finalPayable = finalPayablePaise / 100;

      // Status
      const paymentStatus = finalPayablePaise === 0 ? 'PAID' : 'PENDING';
      const orderStatus = finalPayablePaise > 0
        ? OrderStatus.PENDING
        : OrderStatus.CONFIRMED;

      const order = await tx.order.create({
        data: {
          orderNumber,
          userId,
          subtotal,
          discount: originalSubtotal - subtotal,
          deliveryFee,
          tax,
          couponCode: dto.couponCode || null,
          couponDiscount,
          walletAmountApplied,
          totalAmount: totalBeforeWallet,
          status: orderStatus,
          paymentMethod,
          paymentStatus,
          paymentId: walletTransactionId,
          shippingAddress: resolvedAddress,
          courierName: null,
          trackingNumber: null,
          estimatedDeliveryDate: null,
          items: {
            create: orderItemsData,
          },
        },
        include: {
          items: {
            include: { product: true },
          },
        },
      });

      // Clear ordered items from user cart
      const purchasedProductIds = dto.items.map((i) => i.productId);
      await tx.cartItem.deleteMany({
        where: {
          userId,
          productId: { in: purchasedProductIds },
        },
      });

      return {
        order,
        finalPayablePaise,
      };
    });

    let finalOrder = txResult?.order ?? txResult;
    const finalPayablePaise = txResult?.finalPayablePaise ?? 0;

    const walletSvc = this.walletService;
    if (paymentMethod === 'RAZORPAY' && finalPayablePaise > 0) {
      if (!walletSvc) {
        await this.markOrderPaymentFailed(userId, finalOrder.id, 'Payment gateway unavailable');
        throw new ServiceUnavailableException('Payment gateway is not configured');
      }
      try {
        const gatewayOrder = await walletSvc.createGatewayOrder({
          amountPaise: finalPayablePaise,
          receipt: finalOrder.orderNumber,
          notes: {
            order_id: finalOrder.id,
            order_number: finalOrder.orderNumber,
            user_id: userId,
            type: 'MARKETPLACE_ORDER',
          },
        });
        finalOrder = await this.prisma.order.update({
          where: { id: finalOrder.id },
          data: { gatewayOrderId: gatewayOrder.orderId },
          include: { items: { include: { product: true } } },
        });
        return {
          data: finalOrder,
          gatewayOrder,
          message: 'Order created. Complete Razorpay payment to confirm.',
        };
      } catch (err) {
        await this.markOrderPaymentFailed(
          userId,
          finalOrder.id,
          'Payment gateway order creation failed',
        ).catch(() => null);
        throw err;
      }
    }

    return {
      data: finalOrder,
      message: 'Order placed successfully!',
    };
  }

  async verifyOrderPayment(
    rawUserId: string,
    orderId: string,
    dto: {
      razorpayOrderId: string;
      razorpayPaymentId: string;
      razorpaySignature: string;
    },
  ) {
    const userId = await this.resolveValidUserId(rawUserId);
    if (!dto?.razorpayOrderId || !dto?.razorpayPaymentId || !dto?.razorpaySignature) {
      throw new BadRequestException('razorpayOrderId, razorpayPaymentId and razorpaySignature are required');
    }

    const order = await this.prisma.order.findFirst({
      where: { id: orderId, userId },
      include: { items: { include: { product: true } } },
    });
    if (!order) {
      throw new NotFoundException('Order not found');
    }

    if (order.paymentStatus === 'PAID') {
      if (order.gatewayPaymentId === dto.razorpayPaymentId || order.paymentId === dto.razorpayPaymentId) {
        return { data: order, message: 'Payment already verified' };
      }
      throw new ConflictException('Order has already been paid with a different payment reference');
    }

    if (order.status === OrderStatus.CANCELLED || order.paymentStatus === 'FAILED') {
      throw new BadRequestException('Order is no longer valid for payment');
    }

    if (order.gatewayOrderId && order.gatewayOrderId !== dto.razorpayOrderId) {
      throw new BadRequestException('Razorpay order ID does not match this order');
    }

    const expectedPaise = Math.max(
      0,
      Math.round((order.totalAmount - (order.walletAmountApplied || 0)) * 100),
    );
    if (expectedPaise <= 0) {
      throw new BadRequestException('Order has no remaining gateway balance to verify');
    }
    if (!this.walletService) {
      throw new ServiceUnavailableException('Payment verification service is unavailable');
    }

    await this.walletService.verifyAndCaptureGatewayPayment({
      orderId: dto.razorpayOrderId,
      paymentId: dto.razorpayPaymentId,
      signature: dto.razorpaySignature,
      expectedAmountPaise: expectedPaise,
    });

    const claimed = await this.prisma.order.updateMany({
      where: {
        id: order.id,
        userId,
        paymentStatus: 'PENDING',
        status: { not: OrderStatus.CANCELLED },
      },
      data: {
        paymentStatus: 'PAID',
        status: OrderStatus.CONFIRMED,
        gatewayOrderId: order.gatewayOrderId ?? dto.razorpayOrderId,
        gatewayPaymentId: dto.razorpayPaymentId,
        paymentId: order.paymentId ?? dto.razorpayPaymentId,
      },
    });

    if (claimed.count === 0) {
      const latest = await this.prisma.order.findUnique({
        where: { id: order.id },
        include: { items: { include: { product: true } } },
      });
      if (latest?.paymentStatus === 'PAID' && latest.gatewayPaymentId === dto.razorpayPaymentId) {
        return { data: latest, message: 'Payment already verified' };
      }
      throw new ConflictException('Order state changed during payment verification');
    }

    const updated = await this.prisma.order.findUnique({
      where: { id: order.id },
      include: { items: { include: { product: true } } },
    });
    return {
      data: updated,
      message: 'Payment verified and order confirmed!',
    };
  }

  async markOrderPaymentFailed(rawUserId: string, orderId: string, reason?: string) {
    const userId = await this.resolveValidUserId(rawUserId);

    return await this.prisma.$transaction(async (tx) => {
      const order = await tx.order.findFirst({
        where: { id: orderId, userId },
        include: { items: true },
      });
      if (!order) {
        throw new NotFoundException('Order not found');
      }
      if (order.paymentStatus === 'PAID') {
        throw new BadRequestException('Cannot mark a paid order as failed');
      }
      if (order.status === OrderStatus.CANCELLED && order.paymentStatus === 'FAILED') {
        return { data: order, message: 'Order payment already marked as failed' };
      }

      const claimed = await tx.order.updateMany({
        where: {
          id: order.id,
          userId,
          paymentStatus: 'PENDING',
          status: OrderStatus.PENDING,
        },
        data: {
          paymentStatus: 'FAILED',
          status: OrderStatus.CANCELLED,
          cancelReason: reason || 'Payment failed or cancelled',
          cancelledAt: new Date(),
        },
      });
      if (claimed.count !== 1) {
        const latest = await tx.order.findUnique({
          where: { id: order.id },
          include: { items: true },
        });
        return { data: latest, message: 'Order already updated' };
      }

      for (const item of order.items) {
        await tx.product.update({
          where: { id: item.productId },
          data: { stock: { increment: item.quantity } },
        });
      }

      const walletPaidPaise = Math.max(0, Math.round((order.walletAmountApplied || 0) * 100));
      let refundStatus = 'NONE';
      if (walletPaidPaise > 0) {
        const walletPaid = walletPaidPaise / 100;
        const idempotencyKey = `mkt_refund_${order.id}`;
        const existingRefund = await tx.walletTransaction.findFirst({
          where: { userId, idempotencyKey },
        });
        if (!existingRefund) {
          let wallet = await tx.wallet.findUnique({ where: { userId } });
          if (!wallet) {
            wallet = await tx.wallet.create({ data: { userId, balance: 0 } });
          }
          const updatedWallet = await tx.wallet.update({
            where: { id: wallet.id },
            data: {
              balance: { increment: walletPaid },
              totalRefunded: { increment: walletPaid },
            },
          });
          await tx.walletTransaction.create({
            data: {
              walletId: wallet.id,
              userId,
              type: TransactionType.CREDIT,
              category: WalletTransactionCategory.REFUND,
              amount: walletPaid,
              amountPaise: walletPaidPaise,
              balanceAfter: updatedWallet.balance,
              description: `Wallet refund for failed payment order (${order.orderNumber})`,
              referenceType: 'MARKETPLACE_REFUND',
              referenceId: order.id,
              idempotencyKey,
              status: TransactionStatus.SUCCESS,
            },
          });
        }
        refundStatus = 'REFUNDED';
      }

      const updatedOrder = await tx.order.update({
        where: { id: order.id },
        data: {
          refundAmount: walletPaidPaise / 100,
          refundStatus,
        },
        include: { items: true },
      });

      return {
        data: updatedOrder,
        message: 'Order payment failed; stock restored.',
      };
    });
  }

  // ==========================================
  // 8. ORDER HISTORY & TRACKING
  // ==========================================

  async getOrders(rawUserId: string, status?: string) {
    const userId = await this.resolveValidUserId(rawUserId);

    const where: any = { userId };
    if (status && status !== 'all') {
      where.status = status as OrderStatus;
    }

    const orders = await this.prisma.order.findMany({
      where,
      include: {
        items: {
          include: { product: true },
        },
      },
      orderBy: { createdAt: 'desc' },
    });

    return { data: orders };
  }

  async getOrderById(rawUserId: string, orderId: string) {
    const userId = await this.resolveValidUserId(rawUserId);

    const order = await this.prisma.order.findFirst({
      where: { id: orderId, userId },
      include: {
        items: {
          include: { product: true },
        },
      },
    });

    if (!order) {
      throw new NotFoundException(`Order with ID '${orderId}' not found`);
    }

    return { data: order };
  }

  // ==========================================
  // 9. CANCELLATION & WALLET REFUNDS
  // ==========================================

  async cancelOrder(rawUserId: string, orderId: string, reason: string) {
    const userId = await this.resolveValidUserId(rawUserId);

    const res: any = await this.prisma.$transaction(async (tx) => {
      const order = await tx.order.findFirst({
        where: { id: orderId, userId },
        include: { items: true },
      });

      if (!order) {
        throw new NotFoundException(`Order with ID '${orderId}' not found`);
      }

      const nonCancellableStatuses: OrderStatus[] = [
        OrderStatus.SHIPPED,
        OrderStatus.OUT_FOR_DELIVERY,
        OrderStatus.DELIVERED,
        OrderStatus.CANCELLED,
        OrderStatus.RETURNED,
      ];

      if (nonCancellableStatuses.includes(order.status)) {
        throw new BadRequestException(
          `Order cannot be cancelled in '${order.status}' status. Only pending/confirmed orders can be cancelled.`,
        );
      }

      // Atomic state transition to prevent concurrent double-cancel / double-refund
      const transitioned = await tx.order.updateMany({
        where: {
          id: order.id,
          userId,
          status: { notIn: nonCancellableStatuses },
        },
        data: {
          status: OrderStatus.CANCELLED,
          cancelReason: reason || 'Customer requested cancellation',
          cancelledAt: new Date(),
        },
      });
      if (transitioned.count !== 1) {
        throw new ConflictException('Order has already been cancelled or updated');
      }

      // Restock products and matching variants
      for (const item of order.items) {
        await tx.product.update({
          where: { id: item.productId },
          data: { stock: { increment: item.quantity } },
        });
        if (item.variantId) {
          const prod = await tx.product.findUnique({
            where: { id: item.productId },
            select: { variants: true },
          });
          if (prod && Array.isArray(prod.variants)) {
            const updatedVariants = (prod.variants as any[]).map((v) => {
              if (
                v &&
                (v.id === item.variantId || v.sku === item.variantId) &&
                typeof v.stock === 'number'
              ) {
                return { ...v, stock: v.stock + item.quantity };
              }
              return v;
            });
            await tx.product.update({
              where: { id: item.productId },
              data: { variants: updatedVariants },
            });
          }
        }
      }

      // Refund verified paid amounts (wallet + gateway breakdown; never refund COD)
      let refundAmount = 0;
      let refundStatus = 'NONE';
      const walletPaid = Math.max(0, order.walletAmountApplied || 0);
      const isPaidNonCod =
        order.paymentStatus === 'PAID' && order.paymentMethod !== 'COD';
      const gatewayPaid = isPaidNonCod
        ? Math.max(0, Math.round((order.totalAmount - walletPaid) * 100) / 100)
        : 0;
      const totalRefundable =
        Math.round((walletPaid + gatewayPaid) * 100) / 100;

      if (totalRefundable > 0) {
        refundAmount = totalRefundable;

        if (walletPaid > 0) {
          const idempotencyKey = `mkt_refund_${order.id}`;
          const existingRefund = await tx.walletTransaction.findFirst({
            where: { userId, idempotencyKey },
          });

          if (!existingRefund) {
            let wallet = await tx.wallet.findUnique({ where: { userId } });
            if (!wallet) {
              wallet = await tx.wallet.create({
                data: { userId, balance: 0 },
              });
            }

            const updatedWallet = await tx.wallet.update({
              where: { id: wallet.id },
              data: {
                balance: { increment: walletPaid },
                totalRefunded: { increment: walletPaid },
              },
            });

            await tx.walletTransaction.create({
              data: {
                walletId: wallet.id,
                userId,
                type: TransactionType.CREDIT,
                category: WalletTransactionCategory.REFUND,
                amount: walletPaid,
                amountPaise: Math.round(walletPaid * 100),
                balanceAfter: updatedWallet.balance,
                description: `Wallet refund for cancelled marketplace order (${order.orderNumber})`,
                referenceType: 'MARKETPLACE_REFUND',
                referenceId: order.id,
                idempotencyKey,
                status: TransactionStatus.SUCCESS,
              },
            });
          }
        }

        refundStatus = gatewayPaid > 0 ? 'GATEWAY_REFUND_PENDING' : 'REFUNDED';
      }

      const updatedOrder = await tx.order.update({
        where: { id: order.id },
        data: {
          refundAmount,
          refundStatus,
        },
        include: { items: true },
      });

      let refundMsg = '';
      if (walletPaid > 0 && gatewayPaid > 0) {
        refundMsg = ` ₹${walletPaid} refunded to your Playxera Wallet; ₹${gatewayPaid} gateway refund initiated (pending confirmation).`;
      } else if (walletPaid > 0) {
        refundMsg = ` ₹${walletPaid} has been refunded to your Playxera Wallet.`;
      } else if (gatewayPaid > 0) {
        refundMsg = ` ₹${gatewayPaid} gateway refund initiated (pending confirmation).`;
      }

      return {
        data: updatedOrder,
        gatewayPaidPaise: Math.round(gatewayPaid * 100),
        gatewayPaymentIdForRefund:
          (order as any).gatewayPaymentId ||
          (order.paymentId?.startsWith('pay_') ? order.paymentId : null),
        orderNumber: order.orderNumber,
        message: `Order cancelled successfully.${refundMsg}`,
      };
    });

    const walletSvc = this.walletService;
    if (
      res.gatewayPaidPaise > 0 &&
      res.gatewayPaymentIdForRefund &&
      walletSvc
    ) {
      try {
        const gwRefund = await walletSvc.initiateGatewayRefund({
          paymentId: res.gatewayPaymentIdForRefund,
          amountPaise: res.gatewayPaidPaise,
          notes: { order_id: res.data.id, order_number: res.orderNumber },
        });
        const nextStatus =
          gwRefund.status === 'processed' ? 'REFUNDED' : 'GATEWAY_REFUND_PENDING';
        const updatedWithRefund = await this.prisma.order.update({
          where: { id: res.data.id },
          data: {
            gatewayRefundId: gwRefund.refundId || undefined,
            refundStatus: nextStatus,
          },
          include: { items: true },
        });
        return { data: updatedWithRefund, message: res.message };
      } catch (err: any) {
        this.logger.warn(
          `Gateway refund initiation deferred for order ${res.data.id}: ${err?.message}`,
        );
      }
    }

    return { data: res.data, message: res.message };
  }

  // ==========================================
  // 10. RETURNS & REPLACEMENTS
  // ==========================================

  async requestReturn(
    rawUserId: string,
    orderId: string,
    dto: { reason: string; requestType?: string; comments?: string },
  ) {
    const userId = await this.resolveValidUserId(rawUserId);

    const order = await this.prisma.order.findFirst({
      where: { id: orderId, userId },
    });

    if (!order) {
      throw new NotFoundException(`Order with ID '${orderId}' not found`);
    }

    if (order.status !== OrderStatus.DELIVERED) {
      throw new BadRequestException('Returns or replacements can only be requested after order is delivered');
    }

    const type = (dto.requestType || 'RETURN').toUpperCase();
    const reasonText = `${type}: ${dto.reason}${dto.comments ? ` - ${dto.comments}` : ''}`;

    const updated = await this.prisma.order.update({
      where: { id: order.id },
      data: {
        status: OrderStatus.RETURN_REQUESTED,
        returnReason: reasonText,
        returnStatus: 'REQUESTED',
      },
    });

    return {
      data: updated,
      message: `${type === 'REPLACEMENT' ? 'Replacement' : 'Return'} request submitted for review. Our delivery executive will inspect the product upon pickup.`,
    };
  }

  // ==========================================
  // 11. PRODUCT REVIEWS
  // ==========================================

  async addReview(
    rawUserId: string,
    productId: string,
    dto: { rating: number; comment?: string },
  ) {
    const userId = await this.resolveValidUserId(rawUserId);

    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    const product = await this.prisma.product.findUnique({ where: { id: productId } });

    if (!product) throw new NotFoundException('Product not found');

    const ratingVal = Math.min(5, Math.max(1, dto.rating || 5));

    const review = await this.prisma.productReview.create({
      data: {
        productId,
        userId,
        userName: user?.name || 'Verified Sports Buyer',
        rating: ratingVal,
        comment: dto.comment,
      },
    });

    // Recalculate average rating
    const aggregate = await this.prisma.productReview.aggregate({
      where: { productId },
      _avg: { rating: true },
      _count: { rating: true },
    });

    const newAvg = Math.round((aggregate._avg.rating || ratingVal) * 10) / 10;
    const newCount = aggregate._count.rating || 1;

    await this.prisma.product.update({
      where: { id: productId },
      data: {
        rating: newAvg,
        reviewCount: newCount,
      },
    });

    return {
      data: review,
      message: 'Review submitted successfully!',
    };
  }

  // ==========================================
  // 11. SELLER / PARTNER MANAGEMENT & ANALYTICS
  // ==========================================

  async getSellerAnalytics(sellerId: string) {
    // Find products matching seller
    const products = await this.prisma.product.findMany({
      where: sellerId && sellerId !== 'all' ? { OR: [{ sellerId }, { sellerName: { contains: sellerId } }] } : {},
    });

    const productIds = products.map((p) => p.id);

    // Find orders that contain items from this seller
    const orderItems = await this.prisma.orderItem.findMany({
      where: productIds.length > 0 ? { productId: { in: productIds } } : {},
      include: { order: true, product: true },
    });

    const orderIdSet = new Set<string>();
    let totalSalesRupees = 0;
    const productSoldMap = new Map<string, { name: string; units: number; revenue: number }>();

    for (const item of orderItems) {
      if (item.order && item.order.status !== OrderStatus.CANCELLED) {
        orderIdSet.add(item.orderId);
        const revenue = (item.price || item.unitPrice || 0) * item.quantity;
        totalSalesRupees += revenue;

        const current = productSoldMap.get(item.productId) || {
          name: item.productName || item.product?.name || 'Product',
          units: 0,
          revenue: 0,
        };
        current.units += item.quantity;
        current.revenue += revenue;
        productSoldMap.set(item.productId, current);
      }
    }

    const lowStockCount = products.filter((p) => p.stock <= 5).length;
    const activeProductsCount = products.filter((p) => p.status === ProductStatus.ACTIVE).length;

    // Count return requests
    const returnRequestsCount = await this.prisma.order.count({
      where: {
        returnStatus: { in: ['REQUESTED', 'APPROVED'] },
        items: { some: { productId: { in: productIds } } },
      },
    });

    const topProducts = Array.from(productSoldMap.entries())
      .map(([id, info]) => ({
        productId: id,
        productName: info.name,
        totalUnitsSold: info.units,
        totalRevenueInPaise: Math.round(info.revenue * 100),
      }))
      .sort((a, b) => b.totalRevenueInPaise - a.totalRevenueInPaise)
      .slice(0, 5);

    return {
      data: {
        sellerId: sellerId || 'seller_playxera',
        totalSalesInPaise: Math.round(totalSalesRupees * 100),
        totalOrdersCount: orderIdSet.size,
        activeProductsCount,
        lowStockCount,
        returnRequestsCount,
        conversionRatePercentage: 4.5,
        returnRatePercentage: 1.2,
        topProducts,
      },
    };
  }

  async getSellerOrders(sellerId: string) {
    const products = await this.prisma.product.findMany({
      where: sellerId && sellerId !== 'all' ? { OR: [{ sellerId }, { sellerName: { contains: sellerId } }] } : {},
      select: { id: true },
    });

    const productIds = products.map((p) => p.id);

    const orders = await this.prisma.order.findMany({
      where: productIds.length > 0 ? { items: { some: { productId: { in: productIds } } } } : {},
      include: {
        items: {
          include: { product: true },
        },
        user: {
          select: { id: true, name: true, email: true, mobile: true },
        },
      },
      orderBy: { createdAt: 'desc' },
    });

    const formatted = orders.map((o) => {
      // Filter items to this seller's products if specified
      const relevantItems = productIds.length > 0
        ? o.items.filter((i) => productIds.includes(i.productId))
        : o.items;

      const subtotal = relevantItems.reduce((sum, item) => sum + item.price, 0);
      const commission = Math.round(subtotal * 0.02 * 100) / 100;
      const net = subtotal - commission;

      return {
        id: o.id,
        orderId: o.id,
        orderNumber: o.orderNumber,
        sellerId: sellerId || 'seller_playxera',
        status: o.status,
        subtotalInPaise: Math.round(subtotal * 100),
        commissionInPaise: Math.round(commission * 100),
        netAmountInPaise: Math.round(net * 100),
        courierName: o.courierName,
        trackingNumber: o.trackingNumber,
        customerName: o.user?.name || (o.shippingAddress as any)?.name || 'Sports Buyer',
        customerPhone: o.user?.mobile || (o.shippingAddress as any)?.phone || '',
        shippingAddress: o.shippingAddress,
        items: relevantItems.map((item) => ({
          variantId: item.variantId || item.id,
          productName: item.productName || item.product?.name || 'Product',
          quantity: item.quantity,
          unitPriceInPaise: Math.round(item.unitPrice * 100),
          totalPriceInPaise: Math.round(item.price * 100),
        })),
        createdAt: o.createdAt.toISOString(),
      };
    });

    return { data: formatted };
  }

  async getSellerInventory(sellerId: string) {
    const products = await this.prisma.product.findMany({
      where: sellerId && sellerId !== 'all' ? { OR: [{ sellerId }, { sellerName: { contains: sellerId } }] } : {},
      orderBy: { stock: 'asc' },
    });

    const inventory = products.map((p) => ({
      id: p.id,
      productId: p.id,
      productName: p.name,
      variantId: p.sku || p.id,
      quantity: p.stock,
      availableQuantity: p.stock,
      reservedQuantity: 0,
      isLowStock: p.stock <= 5 && p.stock > 0,
      isOutOfStock: p.stock <= 0,
    }));

    return { data: inventory };
  }

  async updateSellerOrderStatus(
    sellerId: string,
    orderId: string,
    body: { status: OrderStatus; courierName?: string; trackingNumber?: string },
  ) {
    const order = await this.prisma.order.findUnique({
      where: { id: orderId },
      include: { items: { include: { product: { select: { sellerId: true } } } } },
    });

    if (!order) throw new NotFoundException('Order not found');

    const sellerItems = order.items.filter(
      (item: any) =>
        (item.sellerId && item.sellerId === sellerId) ||
        (item.product?.sellerId && item.product.sellerId === sellerId),
    );
    if (sellerItems.length === 0) {
      throw new ForbiddenException(
        'You are not authorized to update fulfillment status for this order',
      );
    }

    const allowedTransitions: Record<string, OrderStatus[]> = {
      [OrderStatus.PENDING]: [OrderStatus.CONFIRMED, OrderStatus.PROCESSING, OrderStatus.CANCELLED],
      [OrderStatus.CONFIRMED]: [OrderStatus.PROCESSING, OrderStatus.PACKED, OrderStatus.SHIPPED, OrderStatus.CANCELLED],
      [OrderStatus.PROCESSING]: [OrderStatus.PACKED, OrderStatus.SHIPPED, OrderStatus.CANCELLED],
      [OrderStatus.PACKED]: [OrderStatus.SHIPPED, OrderStatus.OUT_FOR_DELIVERY],
      [OrderStatus.SHIPPED]: [OrderStatus.OUT_FOR_DELIVERY, OrderStatus.DELIVERED],
      [OrderStatus.OUT_FOR_DELIVERY]: [OrderStatus.DELIVERED],
      [OrderStatus.DELIVERED]: [OrderStatus.RETURN_REQUESTED],
      [OrderStatus.RETURN_REQUESTED]: [OrderStatus.RETURNED],
    };

    const currentSellerStatus: OrderStatus =
      (sellerItems[0] as any).fulfillmentStatus || order.status;
    const allowedNext = allowedTransitions[currentSellerStatus] || [];
    if (body.status !== currentSellerStatus && !allowedNext.includes(body.status)) {
      throw new BadRequestException(
        `Invalid order status transition from '${currentSellerStatus}' to '${body.status}'`,
      );
    }

    const sellerItemIds = sellerItems.map((i: any) => i.id).filter(Boolean);
    const isMultiSeller = sellerItems.length < order.items.length;

    // Derive overall customer order status across all fulfillments
    const derivedStatuses = order.items.map((item: any) =>
      sellerItemIds.includes(item.id)
        ? body.status
        : (item.fulfillmentStatus || order.status),
    );

    let derivedOrderStatus: OrderStatus = body.status;
    if (isMultiSeller) {
      if (derivedStatuses.every((s) => s === OrderStatus.DELIVERED)) {
        derivedOrderStatus = OrderStatus.DELIVERED;
      } else if (derivedStatuses.every((s) => s === OrderStatus.CANCELLED)) {
        derivedOrderStatus = OrderStatus.CANCELLED;
      } else if (
        derivedStatuses.every((s) =>
          [OrderStatus.SHIPPED, OrderStatus.OUT_FOR_DELIVERY, OrderStatus.DELIVERED].includes(s),
        )
      ) {
        derivedOrderStatus = OrderStatus.SHIPPED;
      } else if (
        derivedStatuses.some((s) =>
          [OrderStatus.CONFIRMED, OrderStatus.PROCESSING, OrderStatus.PACKED, OrderStatus.SHIPPED, OrderStatus.OUT_FOR_DELIVERY, OrderStatus.DELIVERED].includes(s),
        )
      ) {
        derivedOrderStatus = OrderStatus.PROCESSING;
      }
    }

    const updateData: any = { status: derivedOrderStatus };
    if (!isMultiSeller) {
      if (body.courierName) updateData.courierName = body.courierName;
      if (body.trackingNumber) updateData.trackingNumber = body.trackingNumber;
    }

    if (derivedOrderStatus === OrderStatus.DELIVERED) {
      updateData.deliveredAt = new Date();
      if (order.paymentMethod === 'COD') {
        updateData.paymentStatus = 'PAID';
      }
    }

    const applyUpdateAndSettlement = async (tx: any) => {
      if (tx.orderItem?.updateMany && sellerItemIds.length > 0) {
        await tx.orderItem.updateMany({
          where: { id: { in: sellerItemIds }, orderId },
          data: {
            fulfillmentStatus: body.status,
            ...(body.courierName ? { courierName: body.courierName } : {}),
            ...(body.trackingNumber ? { trackingNumber: body.trackingNumber } : {}),
          },
        });
      }

      const updatedOrder = await tx.order.update({
        where: { id: orderId },
        data: updateData,
      });

      const isConfirmedPaid =
        order.paymentStatus === 'PAID' ||
        (order.paymentMethod === 'COD' && derivedOrderStatus === OrderStatus.DELIVERED);
      const hasDeliverableItems = sellerItems.some(
        (i: any) => i.fulfillmentStatus !== OrderStatus.CANCELLED,
      );

      if (
        body.status === OrderStatus.DELIVERED &&
        isConfirmedPaid &&
        hasDeliverableItems &&
        this.walletService?.creditMarketplaceSellerEarnings
      ) {
        const orderSubtotalPaise = Math.max(0, Math.round((order.subtotal || 0) * 100));
        const sellerSubtotalPaise = sellerItems.reduce(
          (sum: number, i: any) =>
            sum + Math.round(((i.price ?? i.unitPrice * i.quantity) || 0) * 100),
          0,
        );
        const couponDiscountPaise = Math.max(0, Math.round((order.couponDiscount || 0) * 100));
        const sellerDiscountSharePaise =
          orderSubtotalPaise > 0 && couponDiscountPaise > 0
            ? Math.round((couponDiscountPaise * sellerSubtotalPaise) / orderSubtotalPaise)
            : 0;
        const sellerTaxablePaise = Math.max(0, sellerSubtotalPaise - sellerDiscountSharePaise);
        const commissionPaise = Math.round(sellerTaxablePaise * 0.02);
        const sellerNetPaise = Math.max(0, sellerTaxablePaise - commissionPaise);

        if (sellerNetPaise > 0) {
          await this.walletService.creditMarketplaceSellerEarnings(tx, {
            sellerId,
            orderId: order.id,
            orderNumber: order.orderNumber,
            amountPaise: sellerNetPaise,
            description: `Seller earnings for Order #${order.orderNumber} (net of 2% platform fee)`,
          });
        }
      }

      return updatedOrder;
    };

    const updated = this.prisma.$transaction
      ? await this.prisma.$transaction((tx) => applyUpdateAndSettlement(tx))
      : await applyUpdateAndSettlement(this.prisma);

    return {
      data: updated,
      sellerFulfillmentStatus: body.status,
      isMultiSeller,
      message: `Seller updated fulfillment to ${body.status}`,
    };
  }
}
