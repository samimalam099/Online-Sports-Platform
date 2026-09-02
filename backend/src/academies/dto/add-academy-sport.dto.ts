import { IsString, IsNotEmpty } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class AddAcademySportDto {
  @ApiProperty({ example: 'sport-uuid-id', description: 'ID of the Sport to support' })
  @IsString()
  @IsNotEmpty()
  sportId: string;
}
