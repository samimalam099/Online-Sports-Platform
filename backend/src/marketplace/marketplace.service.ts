import {
  Injectable,
  NotFoundException,
  BadRequestException,
  Logger,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import {
  ProductStatus,
  OrderStatus,
  TransactionType,
  TransactionStatus,
  WalletTransactionCategory,
} from '@prisma/client';

@Injectable()
export class MarketplaceService {
  private readonly logger = new Logger(MarketplaceService.name);

  constructor(private readonly prisma: PrismaService) {}

  public async resolveValidUserId(userId?: string): Promise<string> {
    if (userId && userId !== 'system-user-id' && userId !== 'current_user' && userId !== 'guest') {
      const user = await this.prisma.user.findUnique({ where: { id: userId } });
      if (user) return user.id;
    }
    const firstUser = await this.prisma.user.findFirst();
    if (firstUser) return firstUser.id;
    throw new NotFoundException('No valid user found in the system');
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
    const product = await this.prisma.product.findUnique({
      where: { id },
      include: {
        reviews: {
          orderBy: { createdAt: 'desc' },
          take: 20,
        },
      },
    });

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

    if (data.isDefault) {
      await this.prisma.userAddress.updateMany({
        where: { userId },
        data: { isDefault: false },
      });
    }

    const address = await this.prisma.userAddress.update({
      where: { id: addressId },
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

    let subtotal = 0;
    let originalSubtotal = 0;
    const validatedItems: any[] = [];

    for (const reqItem of dto.items) {
      const product = await this.prisma.product.findUnique({
        where: { id: reqItem.productId },
      });

      if (!product || product.status !== ProductStatus.ACTIVE) {
        throw new BadRequestException(`Product '${product?.name || reqItem.productId}' is not available`);
      }

      let unitPrice = product.price;
      let variantName = 'Standard';
      let availableStock = product.stock;

      if (reqItem.variantId && Array.isArray(product.variants)) {
        const variant = (product.variants as any[]).find((v: any) => v.id === reqItem.variantId);
        if (variant) {
          unitPrice = variant.price || product.price;
          variantName = variant.name || 'Variant';
          availableStock = variant.stock ?? product.stock;
        }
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

    let couponDiscount = 0;
    if (dto.couponCode) {
      const code = dto.couponCode.trim().toUpperCase();
      if (code === 'PLAY10') {
        couponDiscount = Math.min(500, Math.round(subtotal * 0.1));
      } else if (code === 'PLAYXERA' && subtotal >= 999) {
        couponDiscount = 100;
      } else if (code === 'FIRSTSPORTS') {
        couponDiscount = Math.min(300, Math.round(subtotal * 0.15));
      } else {
        throw new BadRequestException(`Coupon code '${code}' is invalid or expired`);
      }
    }

    const totalBeforeWallet = Math.max(0, subtotal + deliveryFee - couponDiscount);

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

    // Resolve address
    let resolvedAddress = dto.shippingAddress;
    if (dto.shippingAddressId) {
      const saved = await this.prisma.userAddress.findUnique({
        where: { id: dto.shippingAddressId },
      });
      if (saved) resolvedAddress = saved;
    }
    if (!resolvedAddress) {
      const defaultAddr = await this.prisma.userAddress.findFirst({
        where: { userId },
        orderBy: [{ isDefault: 'desc' }, { createdAt: 'desc' }],
      });
      resolvedAddress = defaultAddr || {
        name: 'Sports Fan',
        phone: '+91 9999999999',
        addressLine1: 'Main Road',
        city: 'New Delhi',
        state: 'Delhi',
        postalCode: '110001',
      };
    }

    return await this.prisma.$transaction(async (tx) => {
      // 1. Validate items and stock
      let subtotal = 0;
      let originalSubtotal = 0;
      const orderItemsData: any[] = [];

      for (const item of dto.items) {
        const product = await tx.product.findUnique({
          where: { id: item.productId },
        });

        if (!product || product.status !== ProductStatus.ACTIVE) {
          throw new BadRequestException(`Product '${product?.name || item.productId}' is currently unavailable.`);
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
            await tx.product.update({
              where: { id: product.id },
              data: {
                variants,
                stock: { decrement: item.quantity },
              },
            });
          } else {
            // No specific variant match, decrement overall product stock
            if (product.stock < item.quantity) {
              throw new BadRequestException(`Insufficient stock for '${product.name}'. Available: ${product.stock}`);
            }
            await tx.product.update({
              where: { id: product.id },
              data: { stock: { decrement: item.quantity } },
            });
          }
        } else {
          if (product.stock < item.quantity) {
            throw new BadRequestException(`Insufficient stock for '${product.name}'. Available: ${product.stock}`);
          }
          await tx.product.update({
            where: { id: product.id },
            data: { stock: { decrement: item.quantity } },
          });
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

      let couponDiscount = 0;
      if (dto.couponCode) {
        const code = dto.couponCode.trim().toUpperCase();
        if (code === 'PLAY10') {
          couponDiscount = Math.min(500, Math.round(subtotal * 0.1));
        } else if (code === 'PLAYXERA' && subtotal >= 999) {
          couponDiscount = 100;
        } else if (code === 'FIRSTSPORTS') {
          couponDiscount = Math.min(300, Math.round(subtotal * 0.15));
        }
      }

      const totalBeforeWallet = Math.max(0, subtotal + deliveryFee - couponDiscount);
      let walletAmountApplied = 0;
      const paymentMethod = (dto.paymentMethod || 'WALLET').toUpperCase();

      if (paymentMethod === 'WALLET' || dto.useWallet) {
        let wallet = await tx.wallet.findUnique({ where: { userId } });
        if (!wallet) {
          wallet = await tx.wallet.create({
            data: { userId, balance: 0 },
          });
        }

        const needed = paymentMethod === 'WALLET' ? totalBeforeWallet : Math.min(wallet.balance, totalBeforeWallet);
        if (wallet.balance < needed && paymentMethod === 'WALLET') {
          const shortfall = needed - wallet.balance;
          throw new BadRequestException(
            `Insufficient wallet balance (₹${wallet.balance.toFixed(2)}). Need ₹${needed.toFixed(2)}. Shortfall: ₹${shortfall.toFixed(2)}.`,
          );
        }

        walletAmountApplied = needed;
        const updatedWallet = await tx.wallet.update({
          where: { id: wallet.id },
          data: {
            balance: { decrement: walletAmountApplied },
            totalSpent: { increment: walletAmountApplied },
          },
        });

        // Create transaction record
        await tx.walletTransaction.create({
          data: {
            walletId: wallet.id,
            userId,
            type: TransactionType.DEBIT,
            category: WalletTransactionCategory.MARKETPLACE_PAYMENT,
            amount: walletAmountApplied,
            amountPaise: Math.round(walletAmountApplied * 100),
            balanceAfter: updatedWallet.balance,
            description: `Payment for Playxera Sports Order (${orderItemsData.length} items)`,
            referenceType: 'MARKETPLACE_ORDER',
            referenceId: `temp_ref_${Date.now()}`,
            status: TransactionStatus.SUCCESS,
          },
        });
      }

      const finalPayable = Math.max(0, totalBeforeWallet - walletAmountApplied);
      const orderNumber = `PLX-${Date.now().toString().slice(-6)}-${Math.floor(1000 + Math.random() * 9000)}`;

      const estimatedDate = new Date();
      estimatedDate.setDate(estimatedDate.getDate() + 4);

      // Status
      let orderStatus: OrderStatus = OrderStatus.CONFIRMED;
      let paymentStatus = 'PAID';
      if (paymentMethod === 'COD') {
        orderStatus = OrderStatus.PENDING;
        paymentStatus = 'PENDING';
      }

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
          shippingAddress: resolvedAddress,
          courierName: 'BlueDart Express',
          trackingNumber: `TRK${Date.now().toString().slice(-8)}`,
          estimatedDeliveryDate: estimatedDate,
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
        data: order,
        message: 'Order placed successfully!',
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

    return await this.prisma.$transaction(async (tx) => {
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

      // Restock products
      for (const item of order.items) {
        await tx.product.update({
          where: { id: item.productId },
          data: { stock: { increment: item.quantity } },
        });
      }

      // Refund if paid via wallet
      let refundAmount = 0;
      let refundStatus = 'NONE';

      if (order.walletAmountApplied > 0 || order.paymentStatus === 'PAID') {
        refundAmount = order.walletAmountApplied > 0 ? order.walletAmountApplied : order.totalAmount;

        let wallet = await tx.wallet.findUnique({ where: { userId } });
        if (!wallet) {
          wallet = await tx.wallet.create({
            data: { userId, balance: 0 },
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
            userId,
            type: TransactionType.CREDIT,
            category: WalletTransactionCategory.REFUND,
            amount: refundAmount,
            amountPaise: Math.round(refundAmount * 100),
            balanceAfter: updatedWallet.balance,
            description: `Full refund for cancelled marketplace order (${order.orderNumber})`,
            referenceType: 'MARKETPLACE_REFUND',
            referenceId: order.id,
            status: TransactionStatus.SUCCESS,
          },
        });

        refundStatus = 'REFUNDED';
      }

      const updatedOrder = await tx.order.update({
        where: { id: order.id },
        data: {
          status: OrderStatus.CANCELLED,
          cancelReason: reason || 'Customer requested cancellation',
          cancelledAt: new Date(),
          refundAmount,
          refundStatus,
        },
        include: { items: true },
      });

      return {
        data: updatedOrder,
        message: `Order cancelled successfully.${refundAmount > 0 ? ` ₹${refundAmount} has been refunded to your Playxera Wallet.` : ''}`,
      };
    });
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
}
