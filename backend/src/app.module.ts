import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { PrismaModule } from './prisma/prisma.module';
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
import { AdminModule } from './admin/admin.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
    }),
    PrismaModule,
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
    AdminModule,
  ],
})
export class AppModule {}
