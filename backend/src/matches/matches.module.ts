import { Module } from '@nestjs/common';
import { MatchesService } from './matches.service';
import { MatchesController } from './matches.controller';
import { ScoringService } from './scoring.service';
import { ScoringGateway } from './scoring.gateway';
import { SportPerformanceService } from './sport-performance.service';

@Module({
  controllers: [MatchesController],
  providers: [MatchesService, ScoringService, ScoringGateway, SportPerformanceService],
  exports: [MatchesService, ScoringService, ScoringGateway, SportPerformanceService],
})
export class MatchesModule {}
