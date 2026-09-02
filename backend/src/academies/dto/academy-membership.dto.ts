import { IsString, IsNotEmpty, IsOptional, IsNumber, Min } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class JoinAcademyDto {
  @ApiProperty({ example: 'sport-uuid-id', description: 'Sport ID for membership' })
  @IsString()
  @IsNotEmpty()
  sportId: string;

  @ApiPropertyOptional({ example: 'Monthly Training Plan', description: 'Plan name' })
  @IsOptional()
  @IsString()
  planName?: string;

  @ApiPropertyOptional({ example: 100, description: 'Membership fee' })
  @IsOptional()
  @IsNumber()
  @Min(0)
  fee?: number;
}
