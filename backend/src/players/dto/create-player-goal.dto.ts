import { Type } from 'class-transformer';
import {
  IsString,
  IsNotEmpty,
  IsOptional,
  IsNumber,
  Min,
  IsDateString,
} from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreatePlayerGoalDto {
  @ApiProperty({ description: 'Goal title' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiProperty({ description: 'Target value (must be greater than 0)' })
  @Type(() => Number)
  @IsNumber()
  @Min(0.01)
  targetValue: number;

  @ApiPropertyOptional({ description: 'Sport ID' })
  @IsOptional()
  @IsString()
  sportId?: string;

  @ApiPropertyOptional({ description: 'Goal type', example: 'RUNS' })
  @IsOptional()
  @IsString()
  goalType?: string;

  @ApiPropertyOptional({ description: 'Goal unit', example: 'count' })
  @IsOptional()
  @IsString()
  unit?: string;

  @ApiPropertyOptional({ description: 'Goal deadline in ISO date format' })
  @IsOptional()
  @IsDateString()
  deadline?: string;
}
