import { IsString, IsNotEmpty, IsOptional, IsDateString, IsInt, IsNumber, Min, IsIn } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateTournamentDto {
  @ApiProperty({ example: 'Jaipur Premier League 2026', description: 'Tournament name' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiPropertyOptional({ example: 'jaipur-premier-league-2026', description: 'Unique URL slug' })
  @IsOptional()
  @IsString()
  slug?: string;

  @ApiPropertyOptional({ example: 'Annual premier T20 cricket tournament of Rajasthan', description: 'Description' })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiPropertyOptional({ example: 'organizer-uuid', description: 'ID of the organizer' })
  @IsOptional()
  @IsString()
  organizerId?: string;

  @ApiProperty({ example: 'sport-uuid-id', description: 'ID of the sport' })
  @IsString()
  @IsNotEmpty()
  sportId: string;

  @ApiPropertyOptional({ example: 'Sawai Mansingh Stadium', description: 'Venue/Location' })
  @IsOptional()
  @IsString()
  location?: string;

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

  @ApiProperty({ example: '2026-11-01T10:00:00Z', description: 'Start date' })
  @IsDateString()
  startDate: string;

  @ApiProperty({ example: '2026-11-15T18:00:00Z', description: 'End date' })
  @IsDateString()
  endDate: string;

  @ApiPropertyOptional({ example: '2026-09-15T00:00:00Z', description: 'Registration start date' })
  @IsOptional()
  @IsDateString()
  registrationStart?: string;

  @ApiPropertyOptional({ example: '2026-10-25T23:59:59Z', description: 'Registration end date' })
  @IsOptional()
  @IsDateString()
  registrationEnd?: string;

  @ApiPropertyOptional({ example: 16, description: 'Maximum allowed teams' })
  @IsOptional()
  @IsInt()
  @Min(2)
  maxTeams?: number;

  @ApiPropertyOptional({ example: 500, description: 'Entry fee' })
  @IsOptional()
  @IsNumber()
  @Min(0)
  entryFee?: number;

  @ApiPropertyOptional({ example: 'LEAGUE', description: 'Format (LEAGUE, ROUND_ROBIN, GROUP_STAGE, KNOCKOUT, GROUP_AND_KNOCKOUT)' })
  @IsOptional()
  @IsString()
  @IsIn(['LEAGUE', 'ROUND_ROBIN', 'GROUP_STAGE', 'KNOCKOUT', 'GROUP_AND_KNOCKOUT'])
  format?: string;

  @ApiPropertyOptional({ example: 'https://example.com/logo.png', description: 'Tournament logo URL' })
  @IsOptional()
  @IsString()
  logo?: string;
}
