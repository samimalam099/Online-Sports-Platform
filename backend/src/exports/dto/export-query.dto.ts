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

  @ApiPropertyOptional({ description: 'Optional ground ID filter (for ground owner bookings export)' })
  @IsOptional()
  @IsString()
  @MaxLength(64)
  groundId?: string;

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
