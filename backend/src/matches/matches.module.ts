import { Module } from '@nestjs/common';
import { MatchesService } from './matches.service';
import { MatchesController } from './matches.controller';
import { ScoringService } from './scoring.service';
import { ScoringGateway } from './scoring.gateway';

@Module({
  controllers: [MatchesController],
  providers: [MatchesService, ScoringService, ScoringGateway],
  exports: [MatchesService, ScoringService, ScoringGateway],
})
export class MatchesModule {}
