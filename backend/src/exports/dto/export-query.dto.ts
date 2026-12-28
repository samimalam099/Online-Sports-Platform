import { Type } from 'class-transformer';
import {
  IsDateString,
  IsInt,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
} from 'class-validator';
import { ApiPropertyOptional } from '@nestjs/swagger';

export const DEFAULT_EXPORT_LIMIT = 5000;
export const MAX_EXPORT_LIMIT = 10000;

export class ExportQueryDto {
  @ApiPropertyOptional({ description: 'Filter start date (ISO 8601, e.g. 2026-01-01)' })
  @IsOptional()
  @IsDateString()
  fromDate?: string;

  @ApiPropertyOptional({ description: 'Filter end date (ISO 8601, e.g. 2026-12-31)' })
  @IsOptional()
  @IsDateString()
  toDate?: string;

  @ApiPropertyOptional({ description: 'Optional status filter (validated against domain enum)' })
  @IsOptional()
  @IsString()
  @MaxLength(40)
  status?: string;

  @ApiPropertyOptional({
    description: 'Optional payment status filter (SUCCESS, PENDING, FAILED, REFUNDED, UNRECORDED)',
  })
  @IsOptional()
  @IsString()
  @MaxLength(40)
  paymentStatus?: string;

  @ApiPropertyOptional({ description: 'Optional ground ID filter (for ground owner exports)' })
  @IsOptional()
  @IsString()
  @MaxLength(64)
  groundId?: string;

  @ApiPropertyOptional({ description: 'Optional training session/batch ID filter (for academy attendance exports)' })
  @IsOptional()
  @IsString()
  @MaxLength(64)
  batchId?: string;

  @ApiPropertyOptional({ description: 'Optional single-date filter (YYYY-MM-DD, for academy attendance exports)' })
  @IsOptional()
  @IsString()
  @MaxLength(10)
  date?: string;

  @ApiPropertyOptional({ description: 'Optional month filter (YYYY-MM, for academy monthly attendance exports)' })
  @IsOptional()
  @IsString()
  @MaxLength(7)
  month?: string;

  @ApiPropertyOptional({ description: 'Optional student user ID filter (for student-wise attendance exports)' })
  @IsOptional()
  @IsString()
  @MaxLength(64)
  studentId?: string;

  @ApiPropertyOptional({
    description: `Maximum rows per sheet (1-${MAX_EXPORT_LIMIT})`,
    default: DEFAULT_EXPORT_LIMIT,
  })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(MAX_EXPORT_LIMIT)
  limit?: number;
}
