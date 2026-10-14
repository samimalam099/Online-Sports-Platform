import { IsString, IsNotEmpty, IsOptional, IsBoolean } from 'class-validator';

export class CreatePolicyVersionDto {
  @IsString()
  @IsNotEmpty()
  type: string; // PolicyType

  @IsString()
  @IsNotEmpty()
  version: string;

  @IsString()
  @IsNotEmpty()
  content: string;

  @IsString()
  @IsOptional()
  contentHindi?: string;

  @IsString()
  @IsOptional()
  summary?: string;

  @IsString()
  @IsOptional()
  changelog?: string;

  @IsBoolean()
  @IsOptional()
  isPublished?: boolean;
}
