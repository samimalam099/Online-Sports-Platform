import { IsOptional, IsNumber, IsBoolean, IsString, Min, Max } from 'class-validator';
import { ApiPropertyOptional } from '@nestjs/swagger';

export class UpdateCancellationPolicyDto {
  @ApiPropertyOptional({ example: 12, description: 'Minimum cancellation notice hours' })
  @IsOptional()
  @IsNumber()
  @Min(0)
  minimumCancellationHours?: number;

  @ApiPropertyOptional({ example: 100, description: 'Default refund percentage' })
  @IsOptional()
  @IsNumber()
  @Min(0)
  @Max(100)
  refundPercentage?: number;

  @ApiPropertyOptional({ example: true, description: 'Whether cancellation is permitted' })
  @IsOptional()
  @IsBoolean()
  allowCancellation?: boolean;

  @ApiPropertyOptional({ example: true, description: 'Whether rescheduling is permitted' })
  @IsOptional()
  @IsBoolean()
  allowReschedule?: boolean;

  @ApiPropertyOptional({ example: 'Cancellations before 24h get 100% refund', description: 'Policy description' })
  @IsOptional()
  @IsString()
  description?: string;
}
