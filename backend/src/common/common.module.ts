import { Module, Global } from '@nestjs/common';
import { LocationValidationService } from './services/location-validation.service';

@Global()
@Module({
  providers: [LocationValidationService],
  exports: [LocationValidationService],
})
export class CommonModule {}
