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
import { AdminAcademiesController } from './admin-academies.controller';
import { AdminCoachesController } from './admin-coaches.controller';
import { AdminMatchesController } from './admin-matches.controller';
import { AdminTournamentsController } from './admin-tournaments.controller';
import { AdminSportsController } from './admin-sports.controller';
import { AdminAchievementsController } from './admin-achievements.controller';
import { AdminGroundsController } from './admin-grounds.controller';

import { AcademiesModule } from '../academies/academies.module';
import { CoachesModule } from '../coaches/coaches.module';
import { MatchesModule } from '../matches/matches.module';
import { TournamentsModule } from '../tournaments/tournaments.module';
import { SportsModule } from '../sports/sports.module';
import { AchievementsModule } from '../achievements/achievements.module';
import { WalletModule } from '../wallet/wallet.module';
import { AdminWalletController } from './admin-wallet.controller';
import { CancellationModule } from '../cancellation/cancellation.module';
import { MarketplaceModule } from '../marketplace/marketplace.module';

@Module({
  imports: [
    PrismaModule,
    AcademiesModule,
    CoachesModule,
    MatchesModule,
    TournamentsModule,
    SportsModule,
    AchievementsModule,
    WalletModule,
    CancellationModule,
    MarketplaceModule,
  ],
  controllers: [
    AdminDashboardController,
    AdminUsersController,
    AdminGroundsController,
    AdminAuditController,
    AdminNotificationsController,
    AdminBookingsController,
    AdminMarketplaceController,
    AdminAcademiesController,
    AdminCoachesController,
    AdminMatchesController,
    AdminTournamentsController,
    AdminSportsController,
    AdminAchievementsController,
    AdminWalletController,
  ],
  providers: [
    AdminDashboardService,
    AdminUsersService,
    AdminAuditService,
  ],
})
export class AdminModule {}

