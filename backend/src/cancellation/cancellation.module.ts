import { Module } from '@nestjs/common';
import { CancellationRefundService } from './cancellation-refund.service';
import { BookingsCancellationController } from './bookings-cancellation.controller';
import { AdminRefundsController } from './admin-refunds.controller';
import { PrismaModule } from '../prisma/prisma.module';
import { WalletModule } from '../wallet/wallet.module';

@Module({
  imports: [PrismaModule, WalletModule],
  controllers: [BookingsCancellationController, AdminRefundsController],
  providers: [CancellationRefundService],
  exports: [CancellationRefundService],
})
export class CancellationModule {}
