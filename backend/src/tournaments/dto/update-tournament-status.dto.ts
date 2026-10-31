import { IsString, IsNotEmpty, IsIn } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class UpdateTournamentStatusDto {
  @ApiProperty({ example: 'REGISTRATION_OPEN', description: 'New tournament status' })
  @IsString()
  @IsNotEmpty()
  @IsIn([
    'DRAFT',
    'UPCOMING',
    'REGISTRATION_OPEN',
    'REGISTRATION_CLOSED',
    'FIXTURES_GENERATED',
    'ONGOING',
    'COMPLETED',
    'CANCELLED',
  ])
  status: string;
}
