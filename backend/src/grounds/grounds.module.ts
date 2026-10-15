import { Module } from '@nestjs/common';
import { GroundsController } from './grounds.controller';
import { GroundsService } from './grounds.service';
import { PrismaModule } from '../prisma/prisma.module';
import { CancellationModule } from '../cancellation/cancellation.module';
import { WalletModule } from '../wallet/wallet.module';

@Module({
  imports: [PrismaModule, CancellationModule, WalletModule],
  controllers: [GroundsController],
  providers: [GroundsService],
  exports: [GroundsService],
})
export class GroundsModule {}
