import { IsString, IsNotEmpty, Matches, IsOptional, IsArray } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class CreateGroundBookingDto {
  @ApiProperty({ example: '2026-10-15', description: 'Single booking date (YYYY-MM-DD)', required: false })
  @IsOptional()
  @IsString()
  bookingDate?: string;

  @ApiProperty({ example: ['2026-10-15', '2026-10-16'], description: 'Multiple booking dates (YYYY-MM-DD)', required: false })
  @IsOptional()
  @IsArray()
  bookingDates?: string[];

  @ApiProperty({ example: '09:00 AM', description: 'Start time string (HH:mm or HH:mm AM/PM)' })
  @IsString()
  @IsNotEmpty()
  startTime: string;

  @ApiProperty({ example: '10:00 AM', description: 'End time string (HH:mm or HH:mm AM/PM)' })
  @IsString()
  @IsNotEmpty()
  endTime: string;
}
