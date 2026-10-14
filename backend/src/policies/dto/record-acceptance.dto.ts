import { IsString, IsNotEmpty, IsOptional } from 'class-validator';

export class RecordAcceptanceDto {
  @IsString()
  @IsNotEmpty()
  policyVersionId: string;

  @IsString()
  @IsOptional()
  ipAddress?: string;

  @IsString()
  @IsOptional()
  userAgent?: string;
}
