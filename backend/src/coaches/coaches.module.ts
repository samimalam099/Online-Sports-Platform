import { Module } from '@nestjs/common';
import { CoachesService } from './coaches.service';
import { CoachesController } from './coaches.controller';
import { CoachBookingsController } from './coach-bookings.controller';
import { CancellationModule } from '../cancellation/cancellation.module';

@Module({
  imports: [CancellationModule],
  controllers: [CoachesController, CoachBookingsController],
  providers: [CoachesService],
  exports: [CoachesService],
})
export class CoachesModule {}
