import { IsString, IsNotEmpty, IsOptional, IsInt, IsBoolean, Min } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateGameRuleDto {
  @ApiPropertyOptional({ example: 'sport-uuid-id', description: 'ID of the sport' })
  @IsOptional()
  @IsString()
  sportId?: string;

  @ApiProperty({ example: 'LBW (Leg Before Wicket)', description: 'Title of the rule' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiProperty({ example: 'Rule description detailing the requirement', description: 'Full rule description' })
  @IsString()
  @IsNotEmpty()
  description: string;

  @ApiPropertyOptional({ example: 'FOUL_PENALTY', description: 'Rule type (GENERAL, PLAYER, TEAM, MATCH, SCORING, FOUL, TIME, EQUIPMENT, ELIGIBILITY)' })
  @IsOptional()
  @IsString()
  ruleType?: string;

  @ApiPropertyOptional({ example: 1, description: 'Display order' })
  @IsOptional()
  @IsInt()
  @Min(0)
  displayOrder?: number;

  @ApiPropertyOptional({ example: true, description: 'Is rule active' })
  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}
