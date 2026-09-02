import { IsString, IsNotEmpty, IsOptional, IsInt, IsNumber, Min } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateAcademySessionDto {
  @ApiProperty({ example: 'sport-uuid-id', description: 'Sport ID' })
  @IsString()
  @IsNotEmpty()
  sportId: string;

  @ApiPropertyOptional({ example: 'coach-profile-uuid', description: 'Assigned coach ID' })
  @IsOptional()
  @IsString()
  coachId?: string;

  @ApiProperty({ example: 'Cricket Beginner Evening Batch', description: 'Session title' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiPropertyOptional({ example: 'Daily training batch for beginners', description: 'Description' })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiProperty({ example: 'MONDAY', description: 'Day of week (MONDAY, TUESDAY, etc.)' })
  @IsString()
  @IsNotEmpty()
  dayOfWeek: string;

  @ApiProperty({ example: '17:00', description: 'Start time (HH:mm format)' })
  @IsString()
  @IsNotEmpty()
  startTime: string;

  @ApiProperty({ example: '19:00', description: 'End time (HH:mm format)' })
  @IsString()
  @IsNotEmpty()
  endTime: string;

  @ApiPropertyOptional({ example: 120, description: 'Duration in minutes' })
  @IsOptional()
  @IsInt()
  @Min(15)
  durationMinutes?: number;

  @ApiPropertyOptional({ example: 20, description: 'Batch capacity' })
  @IsOptional()
  @IsInt()
  @Min(1)
  capacity?: number;

  @ApiPropertyOptional({ example: 50, description: 'Price per session/month' })
  @IsOptional()
  @IsNumber()
  @Min(0)
  price?: number;
}
