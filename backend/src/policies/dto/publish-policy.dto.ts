import { IsString, IsOptional } from 'class-validator';

export class PublishPolicyDto {
  @IsString()
  @IsOptional()
  notes?: string;
}
