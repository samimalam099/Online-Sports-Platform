import { IsString, IsOptional, IsNumber, IsEnum } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { CoachMode } from '@prisma/client';

export class CreateCoachPricingDto {
  @ApiProperty({ description: 'Coaching mode', enum: CoachMode })
  @IsEnum(CoachMode)
  mode: CoachMode;

  @ApiPropertyOptional({ description: 'Session type (ONE_TO_ONE, GROUP)' })
  @IsOptional()
  @IsString()
  sessionType?: string;

  @ApiPropertyOptional({ description: 'Duration in minutes (e.g. 60)' })
  @IsOptional()
  @IsNumber()
  durationMinutes?: number;

  @ApiProperty({ description: 'Price amount in INR' })
  @IsNumber()
  price: number;
}
