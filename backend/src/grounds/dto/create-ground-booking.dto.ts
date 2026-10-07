import { IsString, IsNotEmpty, Matches, IsOptional, IsArray } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class DateSlotItemDto {
  @ApiProperty({ example: '2026-10-15' })
  @IsString()
  @IsNotEmpty()
  bookingDate: string;

  @ApiProperty({ example: '08:00 AM' })
  @IsString()
  @IsNotEmpty()
  startTime: string;

  @ApiProperty({ example: '09:00 AM' })
  @IsString()
  @IsNotEmpty()
  endTime: string;
}

export class CreateGroundBookingDto {
  @ApiProperty({ example: '2026-10-15', description: 'Single booking date (YYYY-MM-DD)', required: false })
  @IsOptional()
  @IsString()
  bookingDate?: string;

  @ApiProperty({ example: ['2026-10-15', '2026-10-16'], description: 'Multiple booking dates (YYYY-MM-DD)', required: false })
  @IsOptional()
  @IsArray()
  bookingDates?: string[];

  @ApiProperty({ type: [DateSlotItemDto], required: false })
  @IsOptional()
  @IsArray()
  dateSlots?: DateSlotItemDto[];

  @ApiProperty({ example: '09:00 AM', description: 'Start time string', required: false })
  @IsOptional()
  @IsString()
  startTime?: string;

  @ApiProperty({ example: '10:00 AM', description: 'End time string', required: false })
  @IsOptional()
  @IsString()
  endTime?: string;
}
