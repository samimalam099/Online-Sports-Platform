import { Module } from '@nestjs/common';
import { VideoAnalysisController } from './video-analysis.controller';
import { VideoAnalysisService } from './video-analysis.service';
import { PrismaModule } from '../prisma/prisma.module';

@Module({
  imports: [PrismaModule],
  controllers: [VideoAnalysisController],
  providers: [VideoAnalysisService],
  exports: [VideoAnalysisService],
})
export class VideoAnalysisModule {}
