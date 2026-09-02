import { IsString, IsNotEmpty, IsBoolean, IsOptional } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateCoachAvailabilityDto {
  @ApiProperty({ example: 'MONDAY', description: 'Day of week (MONDAY, TUESDAY, etc.)' })
  @IsString()
  @IsNotEmpty()
  dayOfWeek: string;

  @ApiProperty({ example: '06:00', description: 'Start time (HH:mm format)' })
  @IsString()
  @IsNotEmpty()
  startTime: string;

  @ApiProperty({ example: '10:00', description: 'End time (HH:mm format)' })
  @IsString()
  @IsNotEmpty()
  endTime: string;

  @ApiPropertyOptional({ example: true, description: 'Is slot available' })
  @IsOptional()
  @IsBoolean()
  isAvailable?: boolean;
}
