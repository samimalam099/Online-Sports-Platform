import { IsString, IsNotEmpty } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class AddTeamMemberDto {
  @ApiProperty({ example: 'player-profile-uuid', description: 'ID of the PlayerProfile' })
  @IsString()
  @IsNotEmpty()
  playerId: string;
}
