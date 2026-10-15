import { Module } from '@nestjs/common';
import { CoachesService } from './coaches.service';
import { CoachesController } from './coaches.controller';
import { CoachBookingsController } from './coach-bookings.controller';
import { WalletModule } from '../wallet/wallet.module';

@Module({
  imports: [WalletModule],
  controllers: [CoachesController, CoachBookingsController],
  providers: [CoachesService],
  exports: [CoachesService],
})
export class CoachesModule {}
