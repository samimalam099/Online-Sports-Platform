import { IsString, IsNotEmpty, IsIn } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class AssignCaptainDto {
  @ApiProperty({ example: 'player-profile-uuid', description: 'ID of the PlayerProfile' })
  @IsString()
  @IsNotEmpty()
  playerId: string;

  @ApiProperty({ example: 'CAPTAIN', description: 'Role to assign: CAPTAIN or VICE_CAPTAIN' })
  @IsString()
  @IsIn(['CAPTAIN', 'VICE_CAPTAIN'], { message: 'Role must be either CAPTAIN or VICE_CAPTAIN' })
  role: 'CAPTAIN' | 'VICE_CAPTAIN';
}
