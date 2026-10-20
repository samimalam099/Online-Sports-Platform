export interface WalletSummary {
  totalWallets: number;
  totalBalanceLiability: number;
  totalLockedInWithdrawals: number;
  totalMoneyAdded: number;
  totalMoneySpent: number;
  totalRefundsProcessed: number;
  totalAmountWithdrawn: number;
  pendingWithdrawalCount: number;
  pendingWithdrawalAmount: number;
  totalTransactionsRecorded: number;
}

export interface UserWalletItem {
  userId: string;
  name: string;
  email: string;
  mobile: string | null;
  role: string;
  isActive: boolean;
  userCreatedAt: string;
  walletId: string | null;
  balance: number;
  lockedAmount: number;
  availableBalance: number;
  currency: string;
  totalAdded: number;
  totalSpent: number;
  totalRefunded: number;
  totalWithdrawn: number;
  walletUpdatedAt: string | null;
}

export interface WalletTransactionItem {
  id: string;
  walletId: string;
  userId: string;
  type: 'CREDIT' | 'DEBIT';
  category: string | null;
  amount: number;
  amountPaise: number | null;
  balanceAfter: number | null;
  description: string | null;
  referenceId: string | null;
  referenceType: string | null;
  status: string;
  metadata: string | null;
  createdAt: string;
}

export interface WithdrawalRequestItem {
  id: string;
  userId: string;
  walletId: string;
  amount: number;
  status: 'PENDING' | 'PROCESSING' | 'COMPLETED' | 'REJECTED' | 'REVERSED';
  bankName: string;
  accountNumber: string;
  ifscCode: string;
  accountHolderName: string;
  upiId?: string;
  failureReason?: string;
  adminNotes?: string;
  payoutReference?: string;
  createdAt: string;
  processedAt?: string;
  user: {
    id: string;
    name: string;
    email: string;
    mobile: string | null;
  };
}
