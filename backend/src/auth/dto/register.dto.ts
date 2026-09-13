import {
  IsString,
  IsEmail,
  IsOptional,
  IsEnum,
  MinLength,
  Matches,
  ValidateIf,
  IsNotIn,
  IsNotEmpty,
} from 'class-validator';
import { Role } from '@prisma/client';

export class RegisterDto {
  @IsString()
  @IsNotEmpty({ message: 'Full name is required' })
  @MinLength(2, { message: 'Name must be at least 2 characters long' })
  name: string;

  @IsEmail({}, { message: 'Please provide a valid email address' })
  @IsNotEmpty({ message: 'Email address is required' })
  email: string;

  @IsString()
  @IsNotEmpty({ message: 'Mobile number is required' })
  @Matches(/^[0-9]{10}$/, {
    message: 'Mobile number must be a valid 10-digit number',
  })
  mobile: string;

  @IsString()
  @IsNotEmpty({ message: 'Password is required' })
  @MinLength(8, { message: 'Password must be at least 8 characters long' })
  @Matches(/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&_#^~+-=])[A-Za-z\d@$!%*?&_#^~+-=]{8,}$/, {
    message: 'Password must be a mixed strong password (at least 8 characters long, containing uppercase, lowercase, number, and special character e.g. Pass@123)',
  })
  password: string;

  @IsEnum(Role, { message: 'Role must be one of PLAYER, ORGANIZER, or COACH' })
  @IsNotIn([Role.ADMIN], { message: 'Public registration as ADMIN is not allowed' })
  role: Role;

  @ValidateIf((o) => o.role === 'ORGANIZER')
  @IsString()
  @IsNotEmpty({ message: 'Organization name is required for Organizers' })
  organizationName?: string;

  @ValidateIf((o) => o.role === 'COACH')
  @IsString()
  @IsNotEmpty({ message: 'Specialization is required for Coaches' })
  specialization?: string;

  @IsString()
  @IsNotEmpty({ message: 'City is required' })
  city: string;

  @IsString()
  @IsNotEmpty({ message: 'State is required' })
  state: string;

  @IsOptional()
  @IsString()
  country?: string;
}
