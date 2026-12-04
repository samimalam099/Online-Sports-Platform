import { Type } from 'class-transformer';
import { ArrayMinSize, IsArray, IsNotEmpty, IsString, ValidateNested } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';
import { DateSlotItemDto } from './create-ground-booking.dto';

export class CreateGroundReservationDto {
  @ApiProperty({ example: 'res_ground_main' })
  @IsString()
  @IsNotEmpty()
  resourceId: string;

  @ApiProperty({ type: [DateSlotItemDto] })
  @IsArray()
  @ArrayMinSize(1)
  @ValidateNested({ each: true })
  @Type(() => DateSlotItemDto)
  slots: DateSlotItemDto[];
}
