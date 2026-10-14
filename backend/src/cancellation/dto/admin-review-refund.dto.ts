import { IsString, IsNotEmpty, IsOptional, IsNumber, IsIn, Min, Max } from 'class-validator';

export class AdminReviewRefundDto {
  @IsString()
  @IsIn(['APPROVE', 'REJECT', 'OVERRIDE'])
  action: 'APPROVE' | 'REJECT' | 'OVERRIDE';

  @IsString()
  @IsNotEmpty()
  reason: string;

  @IsNumber()
  @IsOptional()
  @Min(0)
  @Max(100)
  overrideRefundPercent?: number;

  @IsString()
  @IsOptional()
  notes?: string;
}
