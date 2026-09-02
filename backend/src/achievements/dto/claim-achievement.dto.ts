import { IsString, IsNotEmpty } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class ClaimAchievementDto {
  @ApiProperty({ example: 'achievement-uuid-id', description: 'ID of the achievement to claim' })
  @IsString()
  @IsNotEmpty()
  achievementId: string;
}
