import { IsString, IsNotEmpty, IsOptional } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateCoachBookingDto {
  @ApiProperty({ description: 'Coach Profile ID' })
  @IsString()
  @IsNotEmpty()
  coachId: string;

  @ApiPropertyOptional({ description: 'Sport ID' })
  @IsOptional()
  @IsString()
  sportId?: string;

  @ApiPropertyOptional({ description: 'Pricing Plan ID' })
  @IsOptional()
  @IsString()
  pricingPlanId?: string;

  @ApiPropertyOptional({ description: 'Coaching Mode (ONLINE, OFFLINE, BOTH)' })
  @IsOptional()
  @IsString()
  mode?: string;

  @ApiPropertyOptional({ description: 'Session Type (ONE_TO_ONE, GROUP)' })
  @IsOptional()
  @IsString()
  sessionType?: string;

  @ApiProperty({ description: 'Booking Date (YYYY-MM-DD)' })
  @IsString()
  @IsNotEmpty()
  date: string;

  @ApiProperty({ description: 'Start Time (e.g. 10:00 AM or 10:00)' })
  @IsString()
  @IsNotEmpty()
  startTime: string;

  @ApiProperty({ description: 'End Time (e.g. 11:00 AM or 11:00)' })
  @IsString()
  @IsNotEmpty()
  endTime: string;

  @ApiPropertyOptional({ description: 'Location address or meeting notes' })
  @IsOptional()
  @IsString()
  locationAddress?: string;

  @ApiPropertyOptional({ description: 'Notes for coach' })
  @IsOptional()
  @IsString()
  notes?: string;
}
