import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Query,
  Param,
  Body,
  UseGuards,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth, ApiQuery } from '@nestjs/swagger';
import { MarketplaceService } from './marketplace.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '@prisma/client';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';

@ApiTags('Marketplace')
@Controller('marketplace')
export class MarketplaceController {
  constructor(private readonly marketplaceService: MarketplaceService) {}

  // ==========================================
  // 1. PRODUCTS & CATEGORIES
  // ==========================================

  @Get('products')
  @ApiOperation({ summary: 'List active marketplace products with multi-filter & sorting' })
  @ApiQuery({ name: 'category', required: false })
  @ApiQuery({ name: 'brand', required: false })
  @ApiQuery({ name: 'search', required: false })
  @ApiQuery({ name: 'minPrice', required: false })
  @ApiQuery({ name: 'maxPrice', required: false })
  @ApiQuery({ name: 'minRating', required: false })
  @ApiQuery({ name: 'inStock', required: false })
  @ApiQuery({ name: 'sortBy', required: false, enum: ['price_asc', 'price_desc', 'rating', 'popularity', 'newest'] })
  @ApiQuery({ name: 'page', required: false })
  @ApiQuery({ name: 'limit', required: false })
  async getProducts(
    @Query('category') category?: string,
    @Query('brand') brand?: string,
    @Query('search') search?: string,
    @Query('minPrice') minPrice?: string,
    @Query('maxPrice') maxPrice?: string,
    @Query('minRating') minRating?: string,
    @Query('inStock') inStock?: string,
    @Query('sortBy') sortBy?: string,
    @Query('page') page = '1',
    @Query('limit') limit = '20',
  ) {
    return this.marketplaceService.getProducts({
      category,
      brand,
      search,
      minPrice: minPrice ? parseFloat(minPrice) : undefined,
      maxPrice: maxPrice ? parseFloat(maxPrice) : undefined,
      minRating: minRating ? parseFloat(minRating) : undefined,
      inStock: inStock === 'true',
      sortBy,
      page: parseInt(page, 10) || 1,
      limit: parseInt(limit, 10) || 20,
    });
  }

  @Get('products/categories')
  @ApiOperation({ summary: 'List marketplace categories with counts and icons' })
  async getCategories() {
    return this.marketplaceService.getCategories();
  }

  @Get('products/brands')
  @ApiOperation({ summary: 'List active marketplace brands' })
  async getBrands() {
    return this.marketplaceService.getBrands();
  }

  @Get('products/:id')
  @ApiOperation({ summary: 'Get single product details, variants, specifications & reviews' })
  async getProductById(@Param('id') id: string) {
    return this.marketplaceService.getProductById(id);
  }

  @Get('delivery/check-pincode')
  @ApiOperation({ summary: 'Check delivery serviceability and estimated date for PIN code' })
  @ApiQuery({ name: 'pincode', required: true })
  async checkPincode(@Query('pincode') pincode: string) {
    return this.marketplaceService.checkPincode(pincode);
  }

  // ==========================================
  // 2. SHOPPING CART (PERSISTENT)
  // ==========================================

  @Get('cart')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get customer shopping cart with real-time price & stock verification' })
  async getCart(@CurrentUser('id') userId: string) {
    return this.marketplaceService.getCart(userId);
  }

  @Post('cart')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Add product variant to customer cart' })
  async addToCart(
    @Body() body: { productId: string; variantId?: string; quantity?: number },
    @CurrentUser('id') userId: string,
  ) {
    return this.marketplaceService.addToCart(userId, body);
  }

  @Patch('cart/:id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Update cart item quantity' })
  async updateCartQuantity(
    @Param('id') cartItemId: string,
    @Body() body: { quantity: number },
    @CurrentUser('id') userId: string,
  ) {
    return this.marketplaceService.updateCartQuantity(userId, cartItemId, body.quantity);
  }

  @Delete('cart/:id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Remove item from cart' })
  async removeFromCart(@Param('id') cartItemId: string, @CurrentUser('id') userId: string) {
    return this.marketplaceService.removeFromCart(userId, cartItemId);
  }

  @Delete('cart')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Clear all items from customer cart' })
  async clearCart(@CurrentUser('id') userId: string) {
    return this.marketplaceService.clearCart(userId);
  }

  // ==========================================
  // 3. WISHLIST
  // ==========================================

  @Get('wishlist')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get customer saved wishlist' })
  async getWishlist(@CurrentUser('id') userId: string) {
    return this.marketplaceService.getWishlist(userId);
  }

  @Post('wishlist')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Add product to customer wishlist' })
  async addToWishlist(
    @Body() body: { productId: string },
    @CurrentUser('id') userId: string,
  ) {
    return this.marketplaceService.addToWishlist(userId, body.productId);
  }

  @Delete('wishlist/:productId')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Remove product from customer wishlist' })
  async removeFromWishlist(
    @Param('productId') productId: string,
    @CurrentUser('id') userId: string,
  ) {
    return this.marketplaceService.removeFromWishlist(userId, productId);
  }

  // ==========================================
  // 4. USER ADDRESSES
  // ==========================================

  @Get('addresses')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get saved delivery addresses for user' })
  async getAddresses(@CurrentUser('id') userId: string) {
    return this.marketplaceService.getAddresses(userId);
  }

  @Post('addresses')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Save new delivery address' })
  async addAddress(
    @Body() body: any,
    @CurrentUser('id') userId: string,
  ) {
    return this.marketplaceService.addAddress(userId, body);
  }

  @Patch('addresses/:id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Update saved delivery address' })
  async updateAddress(
    @Param('id') addressId: string,
    @Body() body: any,
    @CurrentUser('id') userId: string,
  ) {
    return this.marketplaceService.updateAddress(userId, addressId, body);
  }

  @Delete('addresses/:id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Delete delivery address' })
  async deleteAddress(@Param('id') addressId: string, @CurrentUser('id') userId: string) {
    return this.marketplaceService.deleteAddress(userId, addressId);
  }

  // ==========================================
  // 5. CHECKOUT CALCULATION & PRICING
  // ==========================================

  @Post('checkout/calculate')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Strict server-side price, coupon, delivery & wallet calculation' })
  async calculateCheckout(
    @Body() body: {
      items: Array<{ productId: string; variantId?: string; quantity: number }>;
      postalCode?: string;
      couponCode?: string;
      useWallet?: boolean;
    },
    @CurrentUser('id') userId: string,
  ) {
    return this.marketplaceService.calculateCheckout(userId, body);
  }

  // ==========================================
  // 6. ORDER PLACEMENT
  // ==========================================

  @Post('orders')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Place order with atomic inventory reservation & payment handling' })
  async createOrder(
    @Body() body: {
      items: Array<{ productId: string; variantId?: string; quantity: number }>;
      shippingAddressId?: string;
      shippingAddress?: any;
      paymentMethod: string;
      couponCode?: string;
      useWallet?: boolean;
    },
    @CurrentUser('id') userId: string,
  ) {
    return this.marketplaceService.createOrder(userId, body);
  }

  @Post('orders/:id/verify-payment')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Verify Razorpay payment signature & confirm marketplace order' })
  async verifyOrderPayment(
    @Param('id') id: string,
    @Body() body: {
      razorpayOrderId: string;
      razorpayPaymentId: string;
      razorpaySignature: string;
    },
    @CurrentUser('id') userId: string,
  ) {
    return this.marketplaceService.verifyOrderPayment(userId, id, body);
  }

  @Post('orders/:id/payment-failed')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Mark unpaid marketplace gateway order as failed, restock items & refund wallet portion' })
  async markOrderPaymentFailed(
    @Param('id') id: string,
    @Body() body: { reason?: string },
    @CurrentUser('id') userId: string,
  ) {
    return this.marketplaceService.markOrderPaymentFailed(userId, id, body?.reason);
  }

  // ==========================================
  // 7. ORDER HISTORY & DETAILS
  // ==========================================

  @Get('orders')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'List customer orders with status filter' })
  @ApiQuery({ name: 'status', required: false })
  async getOrders(
    @CurrentUser('id') userId: string,
    @Query('status') status?: string,
  ) {
    return this.marketplaceService.getOrders(userId, status);
  }

  @Get('orders/:id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Get complete order details and tracking timeline' })
  async getOrderById(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
  ) {
    return this.marketplaceService.getOrderById(userId, id);
  }

  // ==========================================
  // 8. CANCELLATION & WALLET REFUNDS
  // ==========================================

  @Patch('orders/:id/cancel')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Cancel order, restore product inventory and refund wallet atomically' })
  async cancelOrder(
    @Param('id') id: string,
    @Body() body: { reason: string },
    @CurrentUser('id') userId: string,
  ) {
    return this.marketplaceService.cancelOrder(userId, id, body?.reason || 'Cancelled by customer');
  }

  // ==========================================
  // 9. RETURNS & REPLACEMENTS
  // ==========================================

  @Post('orders/:id/return')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Submit return or replacement request within return window' })
  async requestReturn(
    @Param('id') id: string,
    @Body() body: { reason: string; requestType?: string; comments?: string },
    @CurrentUser('id') userId: string,
  ) {
    return this.marketplaceService.requestReturn(userId, id, body);
  }

  // ==========================================
  // 10. PRODUCT REVIEWS
  // ==========================================

  @Post('products/:id/reviews')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  @ApiOperation({ summary: 'Add verified customer product rating and review' })
  async addReview(
    @Param('id') productId: string,
    @Body() body: { rating: number; comment?: string },
    @CurrentUser('id') userId: string,
  ) {
    return this.marketplaceService.addReview(userId, productId, body);
  }

  // ==========================================
  // 11. SELLER / PARTNER DASHBOARD APIS
  // ==========================================

  @Get('seller/analytics')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Get seller sales, orders, and stock performance analytics' })
  @ApiQuery({ name: 'sellerId', required: false })
  async getSellerAnalytics(@Query('sellerId') sellerId?: string) {
    return this.marketplaceService.getSellerAnalytics(sellerId || 'seller_playxera');
  }

  @Get('seller/orders')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Get orders assigned to seller with commission & fulfillment status' })
  @ApiQuery({ name: 'sellerId', required: false })
  async getSellerOrders(@Query('sellerId') sellerId?: string) {
    return this.marketplaceService.getSellerOrders(sellerId || 'seller_playxera');
  }

  @Get('seller/inventory')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Get seller inventory, stock alerts and availability' })
  @ApiQuery({ name: 'sellerId', required: false })
  async getSellerInventory(@Query('sellerId') sellerId?: string) {
    return this.marketplaceService.getSellerInventory(sellerId || 'seller_playxera');
  }

  @Patch('seller/orders/:id/status')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @ApiOperation({ summary: 'Update fulfillment status, packaging, or courier tracking' })
  async updateSellerOrderStatus(
    @Param('id') id: string,
    @Body() body: { status: any; courierName?: string; trackingNumber?: string },
    @Query('sellerId') sellerId?: string,
  ) {
    return this.marketplaceService.updateSellerOrderStatus(sellerId || 'seller_playxera', id, body);
  }
}
