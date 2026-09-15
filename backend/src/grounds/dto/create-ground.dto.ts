import { IsString, IsNotEmpty, IsOptional, IsNumber, IsBoolean, IsArray, Min, Max } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateGroundDto {
  @ApiProperty({ example: 'Sawai Mansingh Ground', description: 'Ground name' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiPropertyOptional({ example: 'Jaipur', description: 'City' })
  @IsOptional()
  @IsString()
  city?: string;

  @ApiPropertyOptional({ example: 'Rajasthan', description: 'State' })
  @IsOptional()
  @IsString()
  state?: string;

  @ApiPropertyOptional({ example: 'India', description: 'Country' })
  @IsOptional()
  @IsString()
  country?: string;

  @ApiPropertyOptional({ example: 'SMS Stadium Road, Jaipur', description: 'Address' })
  @IsOptional()
  @IsString()
  address?: string;

  @ApiPropertyOptional({ example: 26.8920, description: 'Latitude' })
  @IsOptional()
  @IsNumber()
  @Min(-90)
  @Max(90)
  latitude?: number;

  @ApiPropertyOptional({ example: 75.8050, description: 'Longitude' })
  @IsOptional()
  @IsNumber()
  @Min(-180)
  @Max(180)
  longitude?: number;

  @ApiPropertyOptional({ example: 'OUTDOOR', description: 'Ground type: INDOOR or OUTDOOR' })
  @IsOptional()
  @IsString()
  groundType?: string;

  @ApiPropertyOptional({ example: 800, description: 'Price per hour in INR' })
  @IsOptional()
  @IsNumber()
  @Min(0)
  pricePerHour?: number;

  @ApiPropertyOptional({ example: 'Premium cricket ground with turf pitch', description: 'Description' })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiPropertyOptional({ example: ['Lighting', 'Parking', 'Changing Room'], description: 'List of facilities' })
  @IsOptional()
  @IsArray()
  facilities?: string[];

  @ApiPropertyOptional({ example: ['https://example.com/ground.jpg'], description: 'List of image URLs' })
  @IsOptional()
  @IsArray()
  images?: string[];

  @ApiPropertyOptional({ example: true, description: 'Whether ground is active' })
  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}
