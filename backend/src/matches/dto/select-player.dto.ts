import { IsString, IsNotEmpty, IsOptional } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class SelectPlayerDto {
  @ApiProperty({ example: 'player-profile-uuid', description: 'ID of the PlayerProfile' })
  @IsString()
  @IsNotEmpty()
  playerId: string;

  @ApiProperty({ example: 'team-uuid-id', description: 'ID of the Team' })
  @IsString()
  @IsNotEmpty()
  teamId: string;

  @ApiPropertyOptional({ example: 'SELECTED', description: 'Selection status (SELECTED, SUBSTITUTE, REMOVED)' })
  @IsOptional()
  @IsString()
  selectionStatus?: string;
}
