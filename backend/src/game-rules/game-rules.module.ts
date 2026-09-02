import { Module } from '@nestjs/common';
import { GameRulesService } from './game-rules.service';
import { GameRulesController } from './game-rules.controller';

@Module({
  controllers: [GameRulesController],
  providers: [GameRulesService],
  exports: [GameRulesService],
})
export class GameRulesModule {}
