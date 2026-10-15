import { Module } from '@nestjs/common';
import { TournamentsService } from './tournaments.service';
import { TournamentRegistrationService } from './tournament-registration.service';
import { FixtureService } from './fixture.service';
import { StandingsService } from './standings.service';
import { TournamentsController } from './tournaments.controller';

import { MatchesModule } from '../matches/matches.module';
import { WalletModule } from '../wallet/wallet.module';

@Module({
  imports: [MatchesModule, WalletModule],
  controllers: [TournamentsController],
  providers: [
    TournamentsService,
    TournamentRegistrationService,
    FixtureService,
    StandingsService,
  ],
  exports: [
    TournamentsService,
    TournamentRegistrationService,
    FixtureService,
    StandingsService,
  ],
})
export class TournamentsModule {}
