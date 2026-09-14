import { IsString, IsNotEmpty, IsOptional } from 'class-validator';

export class DeviceTokenDto {
  @IsString()
  @IsNotEmpty()
  token: string;

  @IsString()
  @IsOptional()
  platform?: string;
}
