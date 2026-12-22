import { Module } from '@nestjs/common';
import { ExcelBuilderService } from './excel-builder.service';
import { ExportsService } from './exports.service';
import { ExportsController } from './exports.controller';

@Module({
  controllers: [ExportsController],
  providers: [ExcelBuilderService, ExportsService],
  exports: [ExcelBuilderService],
})
export class ExportsModule {}
