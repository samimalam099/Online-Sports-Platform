import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { resolve } from 'path';
import { PrismaModule } from './prisma/prisma.module';
import { CommonModule } from './common/common.module';
import { HealthModule } from './health/health.module';
import { AuthModule } from './auth/auth.module';
import { UsersModule } from './users/users.module';
import { SportsModule } from './sports/sports.module';
import { GameRulesModule } from './game-rules/game-rules.module';
import { AchievementsModule } from './achievements/achievements.module';
import { PlayersModule } from './players/players.module';
import { TeamsModule } from './teams/teams.module';
import { MatchesModule } from './matches/matches.module';
import { TournamentsModule } from './tournaments/tournaments.module';
import { AcademiesModule } from './academies/academies.module';
import { CoachesModule } from './coaches/coaches.module';
import { GroundsModule } from './grounds/grounds.module';
import { NotificationsModule } from './notifications/notifications.module';
import { MarketplaceModule } from './marketplace/marketplace.module';
import { AdminModule } from './admin/admin.module';
import { LocationsModule } from './locations/locations.module';
import { PlacesModule } from './places/places.module';
import { WalletModule } from './wallet/wallet.module';
import { PoliciesModule } from './policies/policies.module';
import { CancellationModule } from './cancellation/cancellation.module';
import { SearchModule } from './search/search.module';
import { ExportsModule } from './exports/exports.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: [
        resolve(process.cwd(), '../.env'),
        resolve(process.cwd(), '.env'),
        resolve(__dirname, '../../.env'),
        resolve(__dirname, '../../../.env'),
      ],
    }),
    PrismaModule,
    CommonModule,
    HealthModule,
    AuthModule,
    UsersModule,
    SportsModule,
    GameRulesModule,
    AchievementsModule,
    PlayersModule,
    TeamsModule,
    MatchesModule,
    TournamentsModule,
    AcademiesModule,
    CoachesModule,
    GroundsModule,
    NotificationsModule,
    MarketplaceModule,
    AdminModule,
    LocationsModule,
    PlacesModule,
    WalletModule,
    PoliciesModule,
    CancellationModule,
    SearchModule,
    ExportsModule,
  ],
})
export class AppModule {}
