import { api } from './axios';
import {
  WalletSummary,
  UserWalletItem,
  WalletTransactionItem,
  WithdrawalRequestItem,
} from '../types/wallet';

export const walletApi = {
  async getSummary(): Promise<WalletSummary> {
    const res = await api.get('/admin/wallet/summary');
    const payload = res.data.data?.data || res.data.data || res.data;
    return payload;
  },

  async getWallets(params?: {
    search?: string;
    page?: number;
    limit?: number;
  }): Promise<{
    items: UserWalletItem[];
    pagination: {
      total: number;
      page: number;
      limit: number;
      totalPages: number;
    };
  }> {
    const res = await api.get('/admin/wallet/wallets', { params });
    const payload = res.data.data?.data || res.data.data || res.data;
    return {
      items: Array.isArray(payload?.items) ? payload.items : [],
      pagination: payload?.pagination || {
        total: 0,
        page: 1,
        limit: 20,
        totalPages: 1,
      },
    };
  },

  async getUserTransactions(
    userId: string,
    params?: { page?: number; limit?: number },
  ): Promise<{
    transactions: WalletTransactionItem[];
    pagination: {
      total: number;
      page: number;
      limit: number;
      totalPages: number;
    };
  }> {
    const res = await api.get(`/admin/wallet/transactions/${userId}`, { params });
    const payload = res.data.data?.data || res.data.data || res.data;
    return {
      transactions: Array.isArray(payload?.transactions) ? payload.transactions : [],
      pagination: payload?.pagination || {
        total: 0,
        page: 1,
        limit: 20,
        totalPages: 1,
      },
    };
  },

  async adjustBalance(payload: {
    userId: string;
    type: 'CREDIT' | 'DEBIT';
    amount: number;
    reason: string;
  }): Promise<{ message: string; transaction: any; wallet: any }> {
    const res = await api.post('/admin/wallet/adjust', payload);
    return res.data.data || res.data;
  },

  async getWithdrawals(status?: string): Promise<WithdrawalRequestItem[]> {
    const res = await api.get('/admin/wallet/withdrawals', {
      params: status ? { status } : undefined,
    });
    const payload = res.data.data?.data || res.data.data || res.data;
    return Array.isArray(payload) ? payload : [];
  },

  async processWithdrawal(
    id: string,
    payload: {
      action: 'APPROVE' | 'REJECT';
      payoutReference?: string;
      adminNotes?: string;
      failureReason?: string;
    },
  ) {
    const res = await api.patch(`/admin/wallet/withdrawals/${id}`, payload);
    return res.data.data || res.data;
  },
};
