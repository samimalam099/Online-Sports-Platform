import { IsString, IsOptional, IsInt, IsBoolean, IsArray, Min } from 'class-validator';
import { ApiPropertyOptional } from '@nestjs/swagger';

export class UpdateCoachDto {
  @ApiPropertyOptional({ example: 'Certified Senior Cricket Coach', description: 'Bio' })
  @IsOptional()
  @IsString()
  bio?: string;

  @ApiPropertyOptional({ example: 10, description: 'Years of experience' })
  @IsOptional()
  @IsInt()
  @Min(0)
  experienceYears?: number;

  @ApiPropertyOptional({ example: 'Batting Specialist', description: 'Specialization' })
  @IsOptional()
  @IsString()
  specialization?: string;

  @ApiPropertyOptional({ example: 'BCCI Level 2 Coach', description: 'Qualification' })
  @IsOptional()
  @IsString()
  qualification?: string;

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

  @ApiPropertyOptional({ example: '+919876543210', description: 'Contact phone' })
  @IsOptional()
  @IsString()
  phone?: string;

  @ApiPropertyOptional({ example: 'coach@example.com', description: 'Contact email' })
  @IsOptional()
  @IsString()
  email?: string;

  @ApiPropertyOptional({ example: ['BCCI Level 2 Certificate'], description: 'Certifications array' })
  @IsOptional()
  @IsArray()
  certifications?: string[];

  @ApiPropertyOptional({ example: ['State Championship Winner 2024'], description: 'Achievements array' })
  @IsOptional()
  @IsArray()
  achievements?: string[];

  @ApiPropertyOptional({ example: true, description: 'Availability status' })
  @IsOptional()
  @IsBoolean()
  isAvailable?: boolean;
}
