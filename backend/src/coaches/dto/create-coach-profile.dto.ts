import { IsString, IsNotEmpty, IsOptional, IsNumber, IsBoolean } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateCoachProfileDto {
  @ApiPropertyOptional({ description: 'User ID for coach' })
  @IsOptional()
  @IsString()
  userId?: string;

  @ApiPropertyOptional({ description: 'Coach Full Name' })
  @IsOptional()
  @IsString()
  name?: string;

  @ApiPropertyOptional({ description: 'Coach Email' })
  @IsOptional()
  @IsString()
  email?: string;

  @ApiPropertyOptional({ description: 'Coach Phone' })
  @IsOptional()
  @IsString()
  phone?: string;

  @ApiProperty({ description: 'Specialization' })
  @IsString()
  @IsNotEmpty()
  specialization: string;

  @ApiPropertyOptional({ description: 'Sport ID' })
  @IsOptional()
  @IsString()
  sportId?: string;

  @ApiPropertyOptional({ description: 'Experience in years' })
  @IsOptional()
  @IsNumber()
  experienceYears?: number;

  @ApiPropertyOptional({ description: 'Qualification details' })
  @IsOptional()
  @IsString()
  qualification?: string;

  @ApiPropertyOptional({ description: 'City' })
  @IsOptional()
  @IsString()
  city?: string;

  @ApiPropertyOptional({ description: 'State' })
  @IsOptional()
  @IsString()
  state?: string;

  @ApiPropertyOptional({ description: 'Location Address' })
  @IsOptional()
  @IsString()
  locationAddress?: string;

  @ApiPropertyOptional({ description: 'Bio' })
  @IsOptional()
  @IsString()
  bio?: string;

  @ApiPropertyOptional({ description: 'Coaching mode (ONLINE, OFFLINE, BOTH)' })
  @IsOptional()
  @IsString()
  mode?: string;

  @ApiPropertyOptional({ description: 'Online enabled flag' })
  @IsOptional()
  @IsBoolean()
  onlineEnabled?: boolean;

  @ApiPropertyOptional({ description: 'Offline enabled flag' })
  @IsOptional()
  @IsBoolean()
  offlineEnabled?: boolean;

  @ApiPropertyOptional({ description: 'Hourly rate' })
  @IsOptional()
  @IsNumber()
  hourlyRate?: number;

  @ApiPropertyOptional({ description: 'Certifications' })
  @IsOptional()
  @IsString()
  certifications?: string;

  @ApiPropertyOptional({ description: 'Verification Status (VERIFIED, PENDING, REJECTED)' })
  @IsOptional()
  @IsString()
  verificationStatus?: string;
}
