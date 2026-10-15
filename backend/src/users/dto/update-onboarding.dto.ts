import { IsOptional, IsBoolean, IsArray, IsString } from 'class-validator';

export class UpdateOnboardingDto {
  @IsOptional()
  @IsBoolean()
  onboardingCompleted?: boolean;

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  preferredSports?: string[];
}
