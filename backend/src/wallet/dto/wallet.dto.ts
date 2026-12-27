import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsNumber,
  IsString,
  IsNotEmpty,
  IsOptional,
  Min,
  Max,
  IsEnum,
  IsIn,
  IsBoolean,
  Matches,
  Length,
  MaxLength,
} from 'class-validator';

export class InitiateTopupDto {
  @ApiProperty({ description: 'Amount to add to wallet in INR', example: 500 })
  @IsNumber()
  @Min(10, { message: 'Minimum deposit amount is ₹10' })
  @Max(100000, { message: 'Maximum single deposit amount is ₹1,00,000' })
  amount: number;

  @ApiPropertyOptional({
    description: 'Payment method chosen (UPI, CARD, NETBANKING)',
    example: 'UPI',
  })
  @IsOptional()
  @IsString()
  paymentMethod?: string;

  @ApiProperty({ description: '32-character idempotency key for preventing duplicate orders' })
  @IsString()
  @Matches(/^[\da-f]{32}$/i)
  idempotencyKey: string;

  @ApiPropertyOptional({ description: '4-digit Wallet PIN' })
  @IsOptional()
  @IsString()
  pin?: string;
}

export class VerifyTopupDto {
  @ApiProperty({ description: 'Razorpay order ID', example: 'order_9A33XWu170gUtm' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(40)
  @Matches(/^order_[A-Za-z0-9]+$/)
  orderId: string;

  @ApiProperty({ description: 'Razorpay payment ID', example: 'pay_29QQoUBi66xm2f' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(40)
  @Matches(/^pay_[A-Za-z0-9]+$/)
  paymentId: string;

  @ApiProperty({ description: 'Required Razorpay payment signature' })
  @IsString()
  @Matches(/^[\da-f]{64}$/i)
  signature: string;
}

export class PayFromWalletDto {
  @ApiPropertyOptional({ description: 'Optional client-displayed amount in INR (server computes authoritative amount)', example: 450.0 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  amount?: number;

  @ApiProperty({ description: 'Booking, Registration, or Order reference ID' })
  @IsString()
  @IsNotEmpty()
  referenceId: string;

  @ApiProperty({
    description: 'Type of reference',
    enum: [
      'GROUND_BOOKING',
      'GROUND_RESERVATION',
      'TOURNAMENT_REGISTRATION',
      'MARKETPLACE_ORDER',
    ],
    example: 'GROUND_BOOKING',
  })
  @IsString()
  @IsIn([
    'GROUND_BOOKING',
    'GROUND_RESERVATION',
    'TOURNAMENT_REGISTRATION',
    'MARKETPLACE_ORDER',
  ])
  referenceType: string;

  @ApiPropertyOptional({ description: 'Description of transaction' })
  @IsOptional()
  @IsString()
  description?: string;

  @ApiProperty({ description: 'Unique idempotency key (8-128 chars)' })
  @IsString()
  @IsNotEmpty()
  @Length(8, 128)
  idempotencyKey: string;

  @ApiPropertyOptional({ description: 'Wallet PIN when PIN protection is enabled' })
  @IsOptional()
  @IsString()
  pin?: string;
}

export class CreateWithdrawalDto {
  @ApiProperty({ description: 'Withdrawal amount in INR', example: 1000 })
  @IsNumber()
  @Min(100, { message: 'Minimum withdrawal amount is ₹100' })
  @Max(50000, { message: 'Maximum single withdrawal amount is ₹50,000' })
  amount: number;

  @ApiPropertyOptional({ description: 'Saved Bank Account ID' })
  @IsOptional()
  @IsString()
  bankAccountId?: string;

  @ApiPropertyOptional({ description: 'Account Holder Name' })
  @IsOptional()
  @IsString()
  accountHolderName?: string;

  @ApiPropertyOptional({ description: 'Bank Account Number' })
  @IsOptional()
  @IsString()
  accountNumber?: string;

  @ApiPropertyOptional({ description: 'IFSC Code' })
  @IsOptional()
  @IsString()
  ifscCode?: string;

  @ApiPropertyOptional({ description: 'Bank Name' })
  @IsOptional()
  @IsString()
  bankName?: string;

  @ApiPropertyOptional({ description: 'UPI ID for payout' })
  @IsOptional()
  @IsString()
  upiId?: string;

  @ApiPropertyOptional({ description: '4-digit Wallet PIN' })
  @IsOptional()
  @IsString()
  pin?: string;
}

export class CreateBankAccountDto {
  @ApiPropertyOptional({ description: 'Account Holder Name as per bank records', example: 'Rahul Sharma' })
  @IsOptional()
  @IsString()
  accountHolderName?: string;

  @ApiPropertyOptional({ description: 'Bank Account Number', example: '918273645019' })
  @IsOptional()
  @IsString()
  accountNumber?: string;

  @ApiPropertyOptional({ description: 'Bank IFSC Code', example: 'SBIN0001234' })
  @IsOptional()
  @IsString()
  ifscCode?: string;

  @ApiPropertyOptional({ description: 'Bank Name', example: 'State Bank of India' })
  @IsOptional()
  @IsString()
  bankName?: string;

  @ApiPropertyOptional({ description: 'Optional UPI ID', example: 'rahul@okhdfcbank' })
  @IsOptional()
  @IsString()
  upiId?: string;

  @ApiPropertyOptional({ description: 'Set as default payout account' })
  @IsOptional()
  @IsBoolean()
  isDefault?: boolean;
}

export class AdminProcessWithdrawalDto {
  @ApiProperty({ description: 'Action: APPROVE or REJECT', example: 'APPROVE' })
  @IsEnum(['APPROVE', 'REJECT'])
  action: 'APPROVE' | 'REJECT';

  @ApiPropertyOptional({ description: 'Bank payout reference / UTR / transaction ID' })
  @IsOptional()
  @IsString()
  payoutReference?: string;

  @ApiPropertyOptional({ description: 'Reason for rejection if rejected' })
  @IsOptional()
  @IsString()
  failureReason?: string;

  @ApiPropertyOptional({ description: 'Internal admin audit notes' })
  @IsOptional()
  @IsString()
  adminNotes?: string;
}

export class AdminWalletAdjustmentDto {
  @ApiProperty({ description: 'User ID to adjust wallet balance' })
  @IsString()
  @IsNotEmpty()
  userId: string;

  @ApiProperty({ description: 'Adjustment type: CREDIT or DEBIT', example: 'CREDIT' })
  @IsEnum(['CREDIT', 'DEBIT'])
  type: 'CREDIT' | 'DEBIT';

  @ApiProperty({ description: 'Adjustment amount in INR', example: 250.0 })
  @IsNumber()
  @Min(1)
  amount: number;

  @ApiProperty({ description: 'Mandatory recorded reason for audit log', example: 'Goodwill gesture for cancelled tournament' })
  @IsString()
  @IsNotEmpty()
  reason: string;
}


export class SetWalletPinDto {
  @ApiProperty({ description: '4 to 6 digit numeric wallet PIN', example: '1234' })
  @IsString()
  @Matches(/^\d{4,6}$/, { message: 'Wallet PIN must be 4 to 6 digits' })
  pin: string;

  @ApiPropertyOptional({ description: 'Existing PIN (required when updating an existing PIN)', example: '1234' })
  @IsOptional()
  @IsString()
  oldPin?: string;
}

export class VerifyWalletPinDto {
  @ApiProperty({ description: '4 to 6 digit numeric wallet PIN to verify', example: '1234' })
  @IsString()
  @Matches(/^\d{4,6}$/, { message: 'Wallet PIN must be 4 to 6 digits' })
  pin: string;
}

export class UpdateWalletPinSettingsDto {
  @ApiPropertyOptional({ description: 'Enable or disable PIN requirement' })
  @IsOptional()
  @IsBoolean()
  isPinEnabled?: boolean;

  @ApiPropertyOptional({ description: 'Remove configured wallet PIN completely' })
  @IsOptional()
  @IsBoolean()
  removePin?: boolean;

  @ApiPropertyOptional({ description: 'Current wallet PIN (required when disabling or removing PIN protection)' })
  @IsOptional()
  @IsString()
  pin?: string;
}
