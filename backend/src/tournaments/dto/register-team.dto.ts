import { IsString, IsNotEmpty } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class RegisterTeamDto {
  @ApiProperty({ example: 'team-uuid-id', description: 'ID of the Team to register' })
  @IsString()
  @IsNotEmpty()
  teamId: string;
}
