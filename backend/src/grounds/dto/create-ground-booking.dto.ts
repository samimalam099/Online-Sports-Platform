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

  @ApiProperty({ example: '09:00', description: 'Start time in 24-hour HH:mm format' })
  @IsString()
  @IsNotEmpty()
  @Matches(/^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/, {
    message: 'startTime must be in HH:mm 24-hour format (e.g. 09:00 or 14:30)',
  })
  startTime: string;

  @ApiProperty({ example: '10:00', description: 'End time in 24-hour HH:mm format' })
  @IsString()
  @IsNotEmpty()
  @Matches(/^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/, {
    message: 'endTime must be in HH:mm 24-hour format (e.g. 10:00 or 15:30)',
  })
  endTime: string;
}
