import { IsString, IsOptional, IsEnum } from 'class-validator';
import { MatchStatus } from '@prisma/client';

export class UpdateMatchScoreDto {
  @IsString()
  team1Id: string;

  @IsString()
  team1Score: string;

  @IsString()
  team2Id: string;

  @IsString()
  team2Score: string;

  @IsOptional()
  @IsString()
  winnerTeamId?: string;

  @IsOptional()
  @IsString()
  result?: string;

  @IsOptional()
  @IsString()
  resultText?: string;

  @IsOptional()
  @IsEnum(MatchStatus)
  status?: MatchStatus;
}
