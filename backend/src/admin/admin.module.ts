import { Module } from '@nestjs/common';
import { PrismaModule } from '../prisma/prisma.module';
import { AdminDashboardController } from './admin-dashboard.controller';
import { AdminDashboardService } from './admin-dashboard.service';
import { AdminUsersController } from './admin-users.controller';
import { AdminUsersService } from './admin-users.service';
import { AdminAuditController } from './admin-audit.controller';
import { AdminAuditService } from './admin-audit.service';
import { AdminNotificationsController } from './admin-notifications.controller';
import { AdminBookingsController } from './admin-bookings.controller';
import { AdminMarketplaceController } from './admin-marketplace.controller';

@Module({
  imports: [PrismaModule],
  controllers: [
    AdminDashboardController,
    AdminUsersController,
    AdminAuditController,
    AdminNotificationsController,
    AdminBookingsController,
    AdminMarketplaceController,
  ],
  providers: [
    AdminDashboardService,
    AdminUsersService,
    AdminAuditService,
  ],
})
export class AdminModule {}
