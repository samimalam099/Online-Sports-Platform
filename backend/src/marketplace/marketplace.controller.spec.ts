import { GUARDS_METADATA } from '@nestjs/common/constants';
import { Role } from '@prisma/client';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { ROLES_KEY } from '../common/decorators/roles.decorator';
import { RolesGuard } from '../common/guards/roles.guard';
import { AdminMarketplaceController } from '../admin/admin-marketplace.controller';
import { MarketplaceController } from './marketplace.controller';

describe('MarketplaceController access control', () => {
  it('keeps catalog reads public but requires authentication for customer data', () => {
    expect(
      Reflect.getMetadata(GUARDS_METADATA, MarketplaceController.prototype.getProducts),
    ).toBeUndefined();
    expect(
      Reflect.getMetadata(GUARDS_METADATA, MarketplaceController.prototype.getCart),
    ).toEqual([JwtAuthGuard]);
    expect(
      Reflect.getMetadata(GUARDS_METADATA, MarketplaceController.prototype.createOrder),
    ).toEqual([JwtAuthGuard]);
  });

  it('restricts admin marketplace routes to authenticated administrators', () => {
    expect(Reflect.getMetadata(GUARDS_METADATA, AdminMarketplaceController)).toEqual([
      JwtAuthGuard,
      RolesGuard,
    ]);
    expect(Reflect.getMetadata(ROLES_KEY, AdminMarketplaceController)).toEqual([
      Role.ADMIN,
    ]);
  });

  it('restricts seller endpoints to administrators until seller identity is implemented', () => {
    expect(
      Reflect.getMetadata(
        GUARDS_METADATA,
        MarketplaceController.prototype.getSellerAnalytics,
      ),
    ).toEqual([JwtAuthGuard, RolesGuard]);
    expect(
      Reflect.getMetadata(
        ROLES_KEY,
        MarketplaceController.prototype.getSellerAnalytics,
      ),
    ).toEqual([Role.ADMIN]);
  });
});
