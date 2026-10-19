import { IsString, IsNotEmpty, IsOptional, IsBoolean, IsInt, Min } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateSportDto {
  @ApiProperty({ example: 'Cricket', description: 'Name of the sport' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiProperty({ example: 'cricket', description: 'Unique URL slug' })
  @IsString()
  @IsNotEmpty()
  slug: string;

  @ApiPropertyOptional({ example: 'Bat-and-ball team sport', description: 'Detailed description' })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiPropertyOptional({ example: 'cricket-ball', description: 'Icon or image URL' })
  @IsOptional()
  @IsString()
  icon?: string;

  @ApiPropertyOptional({ example: 'https://images.unsplash.com/...', description: 'High-res action banner image URL' })
  @IsOptional()
  @IsString()
  imageUrl?: string;

  @ApiPropertyOptional({ example: true, description: 'Is sport active' })
  @IsOptional()
  @IsBoolean()
  isActive?: boolean;

  @ApiPropertyOptional({ example: true, description: 'Is team sport vs individual' })
  @IsOptional()
  @IsBoolean()
  isTeamSport?: boolean;

  @ApiPropertyOptional({ example: 11, description: 'Minimum players required' })
  @IsOptional()
  @IsInt()
  @Min(1)
  minPlayers?: number;

  @ApiPropertyOptional({ example: 11, description: 'Maximum players allowed per team' })
  @IsOptional()
  @IsInt()
  @Min(1)
  maxPlayers?: number;

  @ApiPropertyOptional({ example: 5, description: 'Allowed substitutes' })
  @IsOptional()
  @IsInt()
  @Min(0)
  substitutes?: number;

  @ApiPropertyOptional({ example: 'RUNS', description: 'Scoring type (e.g. RUNS, GOALS, POINTS, SETS)' })
  @IsOptional()
  @IsString()
  scoringType?: string;

  @ApiPropertyOptional({ example: 'T20', description: 'Match format (e.g. T20, ODI, TEST, STANDARD)' })
  @IsOptional()
  @IsString()
  matchFormat?: string;
}
