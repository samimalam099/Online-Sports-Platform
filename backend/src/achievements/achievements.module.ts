import { Module } from '@nestjs/common';
import { AchievementsService } from './achievements.service';
import { AchievementsController } from './achievements.controller';
import { AchievementEngineService } from './achievement-engine.service';

@Module({
  controllers: [AchievementsController],
  providers: [AchievementsService, AchievementEngineService],
  exports: [AchievementsService, AchievementEngineService],
})
export class AchievementsModule {}
