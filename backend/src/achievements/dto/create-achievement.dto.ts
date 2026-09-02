import { IsString, IsNotEmpty, IsOptional, IsInt, Min } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateAchievementDto {
  @ApiPropertyOptional({ example: 'sport-uuid-id', description: 'Associated sport ID (null for global)' })
  @IsOptional()
  @IsString()
  sportId?: string;

  @ApiProperty({ example: 'Century Striker', description: 'Name of the achievement' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiProperty({ example: 'Score 100 runs in a single cricket match', description: 'Description of achievement' })
  @IsString()
  @IsNotEmpty()
  description: string;

  @ApiPropertyOptional({ example: 'achievement-century', description: 'Icon identifier or badge URL' })
  @IsOptional()
  @IsString()
  icon?: string;

  @ApiProperty({ example: 'RUNS', description: 'Criteria type (e.g. MATCH_WIN, TOURNAMENT_WIN, MATCHES_PLAYED, RUNS, WICKETS, GOALS, ASSISTS, POINTS, STREAK, PARTICIPATION)' })
  @IsString()
  @IsNotEmpty()
  criteriaType: string;

  @ApiPropertyOptional({ example: 100, description: 'Required numeric value for threshold' })
  @IsOptional()
  @IsInt()
  @Min(1)
  criteriaValue?: number;
}
