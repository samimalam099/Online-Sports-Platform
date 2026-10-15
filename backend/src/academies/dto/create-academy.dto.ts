import { IsString, IsNotEmpty, IsOptional, IsBoolean, IsNumber, IsArray, Min } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateAcademyDto {
  @ApiProperty({ example: 'Apex Sports Academy', description: 'Name of the academy' })
  @IsString()
  @IsNotEmpty()
  academyName: string;

  @ApiPropertyOptional({ example: 'Apex Sports Academy', description: 'Alternative name field' })
  @IsOptional()
  @IsString()
  name?: string;

  @ApiPropertyOptional({ example: 'apex-sports-academy', description: 'Unique URL slug' })
  @IsOptional()
  @IsString()
  slug?: string;

  @ApiPropertyOptional({ example: 'Premier multisport training academy', description: 'Description' })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiPropertyOptional({ example: '+919876543210', description: 'Contact phone' })
  @IsOptional()
  @IsString()
  phone?: string;

  @ApiPropertyOptional({ example: 'info@apexacademy.com', description: 'Contact email' })
  @IsOptional()
  @IsString()
  email?: string;

  @ApiPropertyOptional({ example: '123 Stadium Road', description: 'Street address' })
  @IsOptional()
  @IsString()
  address?: string;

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

  @ApiPropertyOptional({ example: '302001', description: 'Postal code' })
  @IsOptional()
  @IsString()
  postalCode?: string;

  @ApiPropertyOptional({ example: 26.9124, description: 'Latitude coordinate' })
  @IsOptional()
  @IsNumber()
  latitude?: number;

  @ApiPropertyOptional({ example: 75.7873, description: 'Longitude coordinate' })
  @IsOptional()
  @IsNumber()
  longitude?: number;

  @ApiPropertyOptional({ example: 'https://example.com/logo.png', description: 'Logo URL' })
  @IsOptional()
  @IsString()
  logoUrl?: string;

  @ApiPropertyOptional({ example: ['https://example.com/img1.png'], description: 'Image URLs array' })
  @IsOptional()
  @IsArray()
  images?: string[];

  @ApiPropertyOptional({ example: ['Floodlights', 'Locker Room'], description: 'Facilities list' })
  @IsOptional()
  @IsArray()
  facilities?: string[];

  @ApiPropertyOptional({ example: '06:00', description: 'Opening time' })
  @IsOptional()
  @IsString()
  openingTime?: string;

  @ApiPropertyOptional({ example: '21:00', description: 'Closing time' })
  @IsOptional()
  @IsString()
  closingTime?: string;

  @ApiPropertyOptional({ example: true, description: 'Does membership require owner approval' })
  @IsOptional()
  @IsBoolean()
  requiresApproval?: boolean;

  @ApiPropertyOptional({ example: ['Cricket', 'Football'], description: 'Supported sports list' })
  @IsOptional()
  @IsArray()
  sports?: string[];

  @ApiPropertyOptional({ example: 'https://example.com/cover.jpg', description: 'Cover image URL' })
  @IsOptional()
  @IsString()
  coverImage?: string;

  @ApiPropertyOptional({ example: 'PENDING', description: 'Verification status' })
  @IsOptional()
  @IsString()
  verificationStatus?: any;

  @ApiPropertyOptional({ example: false, description: 'Is verified' })
  @IsOptional()
  @IsBoolean()
  isVerified?: boolean;
}

