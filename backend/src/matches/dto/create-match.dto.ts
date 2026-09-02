import { IsString, IsNotEmpty, IsOptional, IsDateString, IsInt, Min } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateMatchDto {
  @ApiProperty({ example: 'sport-uuid-id', description: 'ID of the sport' })
  @IsString()
  @IsNotEmpty()
  sportId: string;

  @ApiProperty({ example: 'T20 Cup Semi-Final', description: 'Title of the match' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiPropertyOptional({ example: 'Knockout semi-final match', description: 'Description' })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiPropertyOptional({ example: 'FRIENDLY', description: 'Match type (FRIENDLY, LOCAL, LEAGUE, TOURNAMENT, PRACTICE, OPEN)' })
  @IsOptional()
  @IsString()
  matchType?: string;

  @ApiPropertyOptional({ example: 'Sawai Mansingh Stadium', description: 'Venue name' })
  @IsOptional()
  @IsString()
  venue?: string;

  @ApiPropertyOptional({ example: 'Jaipur', description: 'City' })
  @IsOptional()
  @IsString()
  city?: string;

  @ApiPropertyOptional({ example: 'Rajasthan', description: 'State' })
  @IsOptional()
  @IsString()
  state?: string;

  @ApiPropertyOptional({ example: 'India', description: 'Country' })
  @IsOptional()
  @IsString()
  country?: string;

  @ApiProperty({ example: '2026-10-15T10:00:00Z', description: 'Scheduled date and time' })
  @IsDateString()
  scheduledAt: string;

  @ApiPropertyOptional({ example: '2026-09-10T00:00:00Z', description: 'Registration start time' })
  @IsOptional()
  @IsDateString()
  registrationStart?: string;

  @ApiPropertyOptional({ example: '2026-10-10T23:59:59Z', description: 'Registration end time' })
  @IsOptional()
  @IsDateString()
  registrationEnd?: string;

  @ApiPropertyOptional({ example: 22, description: 'Maximum players' })
  @IsOptional()
  @IsInt()
  @Min(2)
  maxPlayers?: number;

  @ApiPropertyOptional({ example: 'REGISTRATION_OPEN', description: 'Match status (DRAFT, REGISTRATION_OPEN, REGISTRATION_CLOSED, UPCOMING, LIVE, COMPLETED, CANCELLED)' })
  @IsOptional()
  @IsString()
  status?: string;
}
