import { Module } from '@nestjs/common';
import { GroundsController } from './grounds.controller';
import { GroundsService } from './grounds.service';
import { PrismaModule } from '../prisma/prisma.module';
import { CancellationModule } from '../cancellation/cancellation.module';
import { WalletModule } from '../wallet/wallet.module';
import { LocationsModule } from '../locations/locations.module';
import { AuthModule } from '../auth/auth.module';

@Module({
  imports: [AuthModule, PrismaModule, CancellationModule, WalletModule, LocationsModule],
  controllers: [GroundsController],
  providers: [GroundsService],
  exports: [GroundsService],
})
export class GroundsModule {}
