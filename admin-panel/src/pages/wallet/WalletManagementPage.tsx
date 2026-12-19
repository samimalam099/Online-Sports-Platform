import React, { useEffect, useState, useCallback, useRef } from 'react';
import { useSearchParams } from 'react-router-dom';
import { useDebouncedValue } from '../../hooks/useDebouncedValue';
import { walletService } from '../../services/wallet.service';
import {
  WalletSummary,
  UserWalletItem,
  WalletTransactionItem,
  WithdrawalRequestItem,
} from '../../types/wallet';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { Modal } from '../../components/common/Modal';
import { TableSkeleton } from '../../components/common/Skeleton';
import { EmptyState } from '../../components/common/EmptyState';
import {
  Wallet,
  ArrowDownLeft,
  ArrowUpRight,
  RotateCw,
  Search,
  SlidersHorizontal,
  History,
  CheckCircle2,
  XCircle,
  Clock,
  AlertCircle,
  Users,
  ShieldCheck,
  CreditCard,
  PlusCircle,
  MinusCircle,
  HelpCircle,
  Building2,
} from 'lucide-react';
import { formatDate } from '../../utils/formatters';

export const WalletManagementPage: React.FC = () => {
  const [searchParams] = useSearchParams();
  const [activeTab, setActiveTab] = useState<'wallets' | 'withdrawals'>('wallets');

  // Summary State
  const [summary, setSummary] = useState<WalletSummary | null>(null);
  const [summaryLoading, setSummaryLoading] = useState(true);

  // Wallets State
  const [wallets, setWallets] = useState<UserWalletItem[]>([]);
  const [walletsLoading, setWalletsLoading] = useState(true);
  const [search, setSearch] = useState(searchParams.get('search') || '');
  const debouncedSearch = useDebouncedValue(search, 300);
  const walletsReqIdRef = useRef(0);
  const withdrawalsReqIdRef = useRef(0);
  const [page, setPage] = useState(1);
  const [pagination, setPagination] = useState({ total: 0, page: 1, limit: 20, totalPages: 1 });

  // Withdrawal Requests State
  const [withdrawals, setWithdrawals] = useState<WithdrawalRequestItem[]>([]);
  const [withdrawalsLoading, setWithdrawalsLoading] = useState(false);
  const [withdrawalStatusFilter, setWithdrawalStatusFilter] = useState<string>('');

  // Alerts
  const [alertMessage, setAlertMessage] = useState<{ text: string; type: 'success' | 'error' } | null>(null);

  // Modal: Adjust Balance
  const [adjustTargetUser, setAdjustTargetUser] = useState<UserWalletItem | null>(null);
  const [adjustType, setAdjustType] = useState<'CREDIT' | 'DEBIT'>('CREDIT');
  const [adjustAmount, setAdjustAmount] = useState<string>('');
  const [adjustReason, setAdjustReason] = useState<string>('');
  const [adjustSubmitting, setAdjustSubmitting] = useState(false);

  // Modal: Transaction History / Audit Trail
  const [historyTargetUser, setHistoryTargetUser] = useState<UserWalletItem | null>(null);
  const [userTransactions, setUserTransactions] = useState<WalletTransactionItem[]>([]);
  const [historyLoading, setHistoryLoading] = useState(false);

  // Modal: Process Withdrawal
  const [targetWithdrawal, setTargetWithdrawal] = useState<WithdrawalRequestItem | null>(null);
  const [withdrawalAction, setWithdrawalAction] = useState<'APPROVE' | 'REJECT'>('APPROVE');
  const [withdrawalPayoutRef, setWithdrawalPayoutRef] = useState('');
  const [withdrawalAdminNote, setWithdrawalAdminNote] = useState('');
  const [withdrawalFailureReason, setWithdrawalFailureReason] = useState('');
  const [withdrawalSubmitting, setWithdrawalSubmitting] = useState(false);

  const showAlert = (text: string, type: 'success' | 'error') => {
    setAlertMessage({ text, type });
    setTimeout(() => setAlertMessage(null), 4000);
  };

  const formatCurrency = (val?: number | null) => {
    const num = Number(val || 0);
    return `₹${num.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;
  };

  const fetchSummary = async () => {
    setSummaryLoading(true);
    try {
      const data = await walletService.getSummary();
      setSummary(data);
    } catch (err) {
      console.error('Failed to load wallet summary:', err);
    } finally {
      setSummaryLoading(false);
    }
  };

  const fetchWallets = useCallback(async () => {
    const reqId = ++walletsReqIdRef.current;
    setWalletsLoading(true);
    try {
      const res = await walletService.getWallets({
        search: debouncedSearch.trim() || undefined,
        page,
        limit: 20,
      });
      if (reqId !== walletsReqIdRef.current) return;
      setWallets(res.items);
      setPagination(res.pagination);
    } catch (err) {
      if (reqId !== walletsReqIdRef.current) return;
      console.error('Failed to load user wallets:', err);
      showAlert('Failed to load user wallets. Check backend connection.', 'error');
    } finally {
      if (reqId === walletsReqIdRef.current) {
        setWalletsLoading(false);
      }
    }
  }, [debouncedSearch, page]);

  const fetchWithdrawals = useCallback(async () => {
    const reqId = ++withdrawalsReqIdRef.current;
    setWithdrawalsLoading(true);
    try {
      const data = await walletService.getWithdrawals(withdrawalStatusFilter || undefined);
      if (reqId !== withdrawalsReqIdRef.current) return;
      setWithdrawals(data);
    } catch (err) {
      if (reqId !== withdrawalsReqIdRef.current) return;
      console.error('Failed to load withdrawals:', err);
    } finally {
      if (reqId === withdrawalsReqIdRef.current) {
        setWithdrawalsLoading(false);
      }
    }
  }, [withdrawalStatusFilter]);

  useEffect(() => {
    fetchSummary();
  }, []);

  useEffect(() => {
    if (activeTab === 'wallets') {
      fetchWallets();
    } else {
      fetchWithdrawals();
    }
  }, [activeTab, fetchWallets, fetchWithdrawals]);

  useEffect(() => {
    const q = searchParams.get('search');
    if (q !== null && q !== search) {
      setSearch(q);
      setPage(1);
    }
  }, [searchParams]);

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setPage(1);
    fetchWallets();
  };

  const handleOpenAdjustModal = (item: UserWalletItem) => {
    setAdjustTargetUser(item);
    setAdjustType('CREDIT');
    setAdjustAmount('');
    setAdjustReason('');
  };

  const handleExecuteAdjustment = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!adjustTargetUser) return;

    const amountNum = parseFloat(adjustAmount);
    if (!amountNum || amountNum <= 0) {
      showAlert('Please enter a valid amount greater than ₹0', 'error');
      return;
    }

    if (!adjustReason.trim()) {
      showAlert('Reason is required for audit tracking', 'error');
      return;
    }

    if (adjustType === 'DEBIT' && adjustTargetUser.balance < amountNum) {
      showAlert(`Cannot debit ₹${amountNum}. User only has ₹${adjustTargetUser.balance}`, 'error');
      return;
    }

    setAdjustSubmitting(true);
    try {
      const res = await walletService.adjustBalance({
        userId: adjustTargetUser.userId,
        type: adjustType,
        amount: amountNum,
        reason: adjustReason.trim(),
      });

      showAlert(
        `Successfully ${adjustType === 'CREDIT' ? 'credited' : 'debited'} ${formatCurrency(
          amountNum,
        )} to ${adjustTargetUser.name}!`,
        'success',
      );

      setAdjustTargetUser(null);
      fetchWallets();
      fetchSummary();
    } catch (err: any) {
      console.error('Wallet adjustment failed:', err);
      showAlert(
        err.response?.data?.message || err.message || 'Failed to execute wallet adjustment',
        'error',
      );
    } finally {
      setAdjustSubmitting(false);
    }
  };

  const handleOpenHistoryModal = async (item: UserWalletItem) => {
    setHistoryTargetUser(item);
    setHistoryLoading(true);
    try {
      const res = await walletService.getUserTransactions(item.userId);
      setUserTransactions(res.transactions);
    } catch (err) {
      console.error('Failed to load transaction history:', err);
    } finally {
      setHistoryLoading(false);
    }
  };

  const openWithdrawalModal = (w: WithdrawalRequestItem, action: 'APPROVE' | 'REJECT' = 'APPROVE') => {
    setTargetWithdrawal(w);
    setWithdrawalAction(action);
    setWithdrawalPayoutRef(w.payoutReference || '');
    setWithdrawalFailureReason('');
    setWithdrawalAdminNote(w.adminNotes || '');
  };

  const handleProcessWithdrawal = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!targetWithdrawal) return;

    setWithdrawalSubmitting(true);
    try {
      await walletService.processWithdrawal(targetWithdrawal.id, {
        action: withdrawalAction,
        payoutReference: withdrawalAction === 'APPROVE' ? (withdrawalPayoutRef.trim() || undefined) : undefined,
        adminNotes: withdrawalAdminNote.trim() || undefined,
        failureReason: withdrawalAction === 'REJECT' ? withdrawalFailureReason.trim() : undefined,
      });

      showAlert(
        withdrawalAction === 'APPROVE'
          ? 'Withdrawal approved and marked as paid.'
          : 'Withdrawal request rejected and wallet funds restored.',
        'success',
      );
      setTargetWithdrawal(null);
      fetchWithdrawals();
      fetchSummary();
      fetchWallets();
    } catch (err: any) {
      showAlert(err.response?.data?.message || 'Failed to process withdrawal', 'error');
    } finally {
      setWithdrawalSubmitting(false);
    }
  };

  // Projected balance calculation
  const currentBal = adjustTargetUser ? adjustTargetUser.balance : 0;
  const enteredAmount = parseFloat(adjustAmount) || 0;
  const projectedBal =
    adjustType === 'CREDIT' ? currentBal + enteredAmount : Math.max(0, currentBal - enteredAmount);

  return (
    <div className="space-y-6">
      {/* Top Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-ink-primary flex items-center gap-2">
            <Wallet className="w-7 h-7 text-accent" />
            Wallets & Financial Management
          </h1>
          <p className="text-ink-muted text-sm mt-1">
            Control user wallet balances, audit transactions, process withdrawals, and monitor platform liquidity.
          </p>
        </div>

        <div className="flex items-center gap-3">
          <Button
            variant="outline"
            onClick={() => {
              fetchSummary();
              if (activeTab === 'wallets') fetchWallets();
              else fetchWithdrawals();
            }}
          >
            <RotateCw className={`w-4 h-4 mr-2 ${walletsLoading ? 'animate-spin' : ''}`} />
            Refresh
          </Button>
        </div>
      </div>

      {/* Alert Banner */}
      {alertMessage && (
        <div
          className={`p-4 rounded-xl border text-sm font-medium transition-all shadow-lg flex items-center gap-3 ${
            alertMessage.type === 'success'
              ? 'bg-emerald-950/60 border-emerald-700 text-emerald-200'
              : 'bg-rose-950/60 border-rose-700 text-rose-200'
          }`}
        >
          {alertMessage.type === 'success' ? (
            <CheckCircle2 className="w-5 h-5 text-brand shrink-0" />
          ) : (
            <AlertCircle className="w-5 h-5 text-rose-600 shrink-0" />
          )}
          <span>{alertMessage.text}</span>
        </div>
      )}

      {/* Financial Metrics Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4">
        <Card className="p-4 bg-surface border-line">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold text-ink-muted uppercase tracking-wider">
              Total Wallet Balances
            </span>
            <div className="p-2 rounded-lg bg-emerald-500/10 text-brand">
              <Wallet className="w-4 h-4" />
            </div>
          </div>
          <div className="mt-3">
            <div className="text-xl font-bold text-ink-primary">
              {summaryLoading ? '...' : formatCurrency(summary?.totalBalanceLiability)}
            </div>
            <p className="text-[11px] text-ink-muted mt-1">Platform user liquidity</p>
          </div>
        </Card>

        <Card className="p-4 bg-surface border-line">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold text-ink-muted uppercase tracking-wider">
              Total Money Added
            </span>
            <div className="p-2 rounded-lg bg-indigo-50 text-accent">
              <ArrowDownLeft className="w-4 h-4" />
            </div>
          </div>
          <div className="mt-3">
            <div className="text-xl font-bold text-accent">
              {summaryLoading ? '...' : formatCurrency(summary?.totalMoneyAdded)}
            </div>
            <p className="text-[11px] text-ink-muted mt-1">UPI & Razorpay top-ups</p>
          </div>
        </Card>

        <Card className="p-4 bg-surface border-line">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold text-ink-muted uppercase tracking-wider">
              Total Money Spent
            </span>
            <div className="p-2 rounded-lg bg-purple-500/10 text-purple-600">
              <ArrowUpRight className="w-4 h-4" />
            </div>
          </div>
          <div className="mt-3">
            <div className="text-xl font-bold text-purple-600">
              {summaryLoading ? '...' : formatCurrency(summary?.totalMoneySpent)}
            </div>
            <p className="text-[11px] text-ink-muted mt-1">Ground & coach bookings</p>
          </div>
        </Card>

        <Card className="p-4 bg-surface border-line">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold text-ink-muted uppercase tracking-wider">
              Total Wallets
            </span>
            <div className="p-2 rounded-lg bg-indigo-500/10 text-indigo-400">
              <Users className="w-4 h-4" />
            </div>
          </div>
          <div className="mt-3">
            <div className="text-xl font-bold text-ink-primary">
              {summaryLoading ? '...' : summary?.totalWallets ?? 0}
            </div>
            <p className="text-[11px] text-ink-muted mt-1">Active customer wallets</p>
          </div>
        </Card>

        <Card className="p-4 bg-surface border-line">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold text-ink-muted uppercase tracking-wider">
              Pending Payouts
            </span>
            <div className="p-2 rounded-lg bg-amber-500/10 text-amber-600">
              <Clock className="w-4 h-4" />
            </div>
          </div>
          <div className="mt-3">
            <div className="text-xl font-bold text-amber-600">
              {summaryLoading ? '...' : formatCurrency(summary?.pendingWithdrawalAmount)}
            </div>
            <p className="text-[11px] text-ink-muted mt-1">
              {summary?.pendingWithdrawalCount ?? 0} requests awaiting review
            </p>
          </div>
        </Card>
      </div>

      {/* Navigation Tabs */}
      <div className="flex border-b border-line gap-6">
        <button
          onClick={() => setActiveTab('wallets')}
          className={`pb-3 text-sm font-semibold transition-all relative flex items-center gap-2 ${
            activeTab === 'wallets'
              ? 'text-accent border-b-2 border-blue-500'
              : 'text-ink-muted hover:text-ink-primary'
          }`}
        >
          <Wallet className="w-4 h-4" />
          User Wallets & Balances ({pagination.total})
        </button>

        <button
          onClick={() => setActiveTab('withdrawals')}
          className={`pb-3 text-sm font-semibold transition-all relative flex items-center gap-2 ${
            activeTab === 'withdrawals'
              ? 'text-accent border-b-2 border-blue-500'
              : 'text-ink-muted hover:text-ink-primary'
          }`}
        >
          <Building2 className="w-4 h-4" />
          Withdrawal Requests
          {summary && summary.pendingWithdrawalCount > 0 && (
            <span className="ml-1 px-1.5 py-0.5 rounded-full text-[10px] bg-amber-500/20 text-amber-600 border border-amber-500/30">
              {summary.pendingWithdrawalCount}
            </span>
          )}
        </button>
      </div>

      {/* TAB 1: User Wallets List */}
      {activeTab === 'wallets' && (
        <Card className="bg-surface border-line overflow-hidden">
          {/* Search bar */}
          <div className="p-4 border-b border-line flex flex-col sm:flex-row gap-3 items-center justify-between">
            <form onSubmit={handleSearchSubmit} className="relative w-full sm:w-96">
              <Search className="w-4 h-4 text-ink-muted absolute left-3 top-1/2 -translate-y-1/2" />
              <input
                type="text"
                placeholder="Search by User Name, Mobile, or Email..."
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                className="w-full pl-9 pr-4 py-2 bg-surface-subtle border border-line-strong/80 rounded-lg text-sm text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-blue-500 transition-colors"
              />
            </form>

            <div className="text-xs text-ink-muted">
              Showing page {pagination.page} of {pagination.totalPages} ({pagination.total} users)
            </div>
          </div>

          {/* Wallets Table */}
          {walletsLoading ? (
            <div className="p-6">
              <TableSkeleton rows={6} />
            </div>
          ) : wallets.length === 0 ? (
            <div className="p-12">
              <EmptyState
                icon={<Wallet className="w-10 h-10 text-ink-muted" />}
                title="No User Wallets Found"
                description={
                  search
                    ? `No users matching "${search}". Try searching with another name or mobile number.`
                    : 'No registered user accounts found.'
                }
              />
            </div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full text-left text-sm text-ink-secondary">
                <thead className="bg-surface-subtle/60 text-[11px] uppercase tracking-wider text-ink-muted font-semibold border-b border-line">
                  <tr>
                    <th className="py-3 px-4">User Details</th>
                    <th className="py-3 px-4">Contact</th>
                    <th className="py-3 px-4 text-right">Current Balance</th>
                    <th className="py-3 px-4 text-right">Locked (Payout)</th>
                    <th className="py-3 px-4 text-right">Total Added / Spent</th>
                    <th className="py-3 px-4 text-center">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-line">
                  {wallets.map((item) => (
                    <tr
                      key={item.userId}
                      className="hover:bg-surface-subtle/60 transition-colors group"
                    >
                      <td className="py-3.5 px-4">
                        <div className="flex items-center gap-3">
                          <div className="w-9 h-9 rounded-full bg-indigo-50 border border-indigo-200 flex items-center justify-center text-accent font-bold text-sm shrink-0">
                            {item.name ? item.name.charAt(0).toUpperCase() : 'U'}
                          </div>
                          <div>
                            <div className="font-semibold text-ink-primary flex items-center gap-2">
                              {item.name || 'Unnamed User'}
                              <span className="text-[10px] px-1.5 py-0.5 rounded bg-surface-subtle text-ink-muted border border-line-strong/60 font-mono">
                                {item.role}
                              </span>
                            </div>
                            <div className="text-xs text-ink-muted font-mono mt-0.5">
                              ID: {item.userId.slice(0, 8)}...
                            </div>
                          </div>
                        </div>
                      </td>

                      <td className="py-3.5 px-4">
                        <div className="text-ink-secondary font-medium">{item.mobile || '—'}</div>
                        <div className="text-xs text-ink-muted">{item.email}</div>
                      </td>

                      <td className="py-3.5 px-4 text-right">
                        <span className="text-base font-bold text-brand font-mono">
                          {formatCurrency(item.balance)}
                        </span>
                      </td>

                      <td className="py-3.5 px-4 text-right">
                        <span
                          className={`font-mono text-xs ${
                            item.lockedAmount > 0 ? 'text-amber-600 font-semibold' : 'text-ink-muted'
                          }`}
                        >
                          {formatCurrency(item.lockedAmount)}
                        </span>
                      </td>

                      <td className="py-3.5 px-4 text-right">
                        <div className="text-xs font-mono text-accent">
                          +{formatCurrency(item.totalAdded)}
                        </div>
                        <div className="text-xs font-mono text-purple-600">
                          -{formatCurrency(item.totalSpent)}
                        </div>
                      </td>

                      <td className="py-3.5 px-4 text-center">
                        <div className="flex items-center justify-center gap-2">
                          <Button
                            size="sm"
                            variant="primary"
                            onClick={() => handleOpenAdjustModal(item)}
                            className="bg-brand hover:bg-brand-hover text-xs py-1.5 px-3 flex items-center gap-1.5"
                          >
                            <SlidersHorizontal className="w-3.5 h-3.5" />
                            Adjust Balance
                          </Button>

                          <Button
                            size="sm"
                            variant="outline"
                            onClick={() => handleOpenHistoryModal(item)}
                            className="text-xs py-1.5 px-2.5 text-ink-secondary hover:text-white"
                            title="View Transaction Audit Ledger"
                          >
                            <History className="w-3.5 h-3.5" />
                          </Button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}

          {/* Pagination Controls */}
          {pagination.totalPages > 1 && (
            <div className="p-4 border-t border-line flex items-center justify-between">
              <Button
                variant="outline"
                size="sm"
                disabled={page <= 1}
                onClick={() => setPage((p) => Math.max(1, p - 1))}
              >
                Previous
              </Button>
              <span className="text-xs text-ink-muted">
                Page {page} of {pagination.totalPages}
              </span>
              <Button
                variant="outline"
                size="sm"
                disabled={page >= pagination.totalPages}
                onClick={() => setPage((p) => Math.min(pagination.totalPages, p + 1))}
              >
                Next
              </Button>
            </div>
          )}
        </Card>
      )}

      {/* TAB 2: Withdrawal Requests */}
      {activeTab === 'withdrawals' && (
        <Card className="bg-surface border-line overflow-hidden">
          <div className="p-4 border-b border-line flex items-center justify-between">
            <div className="flex items-center gap-2">
              <span className="text-xs text-ink-muted font-semibold uppercase">Status Filter:</span>
              <select
                value={withdrawalStatusFilter}
                onChange={(e) => setWithdrawalStatusFilter(e.target.value)}
                className="bg-surface-subtle border border-line-strong text-ink-primary text-xs rounded-lg px-2.5 py-1.5 focus:outline-none focus:border-blue-500"
              >
                <option value="">All Statuses</option>
                <option value="PENDING">PENDING</option>
                <option value="PROCESSING">PROCESSING</option>
                <option value="COMPLETED">COMPLETED</option>
                <option value="FAILED">FAILED</option>
                <option value="REVERSED">REVERSED</option>
              </select>
            </div>

            <div className="text-xs text-ink-muted">
              Total Requests: {withdrawals.length}
            </div>
          </div>

          {withdrawalsLoading ? (
            <div className="p-6">
              <TableSkeleton rows={4} />
            </div>
          ) : withdrawals.length === 0 ? (
            <div className="p-12">
              <EmptyState
                icon={<Building2 className="w-10 h-10 text-ink-muted" />}
                title="No Withdrawal Requests"
                description="No users have requested bank account payouts matching this filter."
              />
            </div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full text-left text-sm text-ink-secondary">
                <thead className="bg-surface-subtle/60 text-[11px] uppercase tracking-wider text-ink-muted font-semibold border-b border-line">
                  <tr>
                    <th className="py-3 px-4">User</th>
                    <th className="py-3 px-4">Bank & Account Details</th>
                    <th className="py-3 px-4 text-right">Amount</th>
                    <th className="py-3 px-4 text-center">Status</th>
                    <th className="py-3 px-4">Requested Date</th>
                    <th className="py-3 px-4 text-center">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-line">
                  {withdrawals.map((w) => (
                    <tr key={w.id} className="hover:bg-surface-subtle/60 transition-colors">
                      <td className="py-3.5 px-4">
                        <div className="font-semibold text-ink-primary">{w.user?.name || 'User'}</div>
                        <div className="text-xs text-ink-muted">{w.user?.mobile || w.user?.email}</div>
                      </td>

                      <td className="py-3.5 px-4 font-mono text-xs">
                        <div className="text-ink-primary font-semibold">{w.bankName}</div>
                        <div className="text-ink-muted">A/C: {w.accountNumber}</div>
                        <div className="text-ink-muted">IFSC: {w.ifscCode} • {w.accountHolderName}</div>
                      </td>

                      <td className="py-3.5 px-4 text-right font-mono font-bold text-base text-amber-600">
                        {formatCurrency(w.amount)}
                      </td>

                      <td className="py-3.5 px-4 text-center">
                        <span
                          className={`px-2 py-0.5 rounded text-xs font-semibold uppercase ${
                            w.status === 'COMPLETED'
                              ? 'bg-emerald-500/10 text-brand border border-emerald-500/20'
                              : w.status === 'PENDING'
                              ? 'bg-amber-500/10 text-amber-600 border border-amber-500/20'
                              : w.status === 'PROCESSING'
                              ? 'bg-indigo-50 text-accent border border-indigo-200'
                              : 'bg-rose-500/10 text-rose-600 border border-rose-500/20'
                          }`}
                        >
                          {w.status}
                        </span>
                      </td>

                      <td className="py-3.5 px-4 text-xs text-ink-muted">
                        {formatDate(w.createdAt)}
                      </td>

                      <td className="py-3.5 px-4 text-center">
                        <div className="flex items-center justify-center gap-1.5 flex-wrap">
                          <Button
                            size="sm"
                            variant="outline"
                            onClick={() => openWithdrawalModal(w, 'APPROVE')}
                            className="border-line-strong text-ink-secondary hover:bg-surface-hover text-xs py-1 px-2"
                          >
                            Details
                          </Button>
                          {(w.status === 'PENDING' || w.status === 'PROCESSING') && (
                            <>
                              <Button
                                size="sm"
                                variant="outline"
                                onClick={() => openWithdrawalModal(w, 'APPROVE')}
                                className="border-emerald-700/60 text-brand hover:bg-emerald-950/40 text-xs py-1 px-2"
                              >
                                Approve
                              </Button>
                              <Button
                                size="sm"
                                variant="outline"
                                onClick={() => openWithdrawalModal(w, 'REJECT')}
                                className="border-rose-700/60 text-rose-600 hover:bg-rose-950/40 text-xs py-1 px-2"
                              >
                                Reject
                              </Button>
                            </>
                          )}
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </Card>
      )}

      {/* MODAL 1: Adjust Balance */}
      <Modal
        isOpen={!!adjustTargetUser}
        onClose={() => setAdjustTargetUser(null)}
        title="Admin Balance Control & Adjustment"
        maxWidth="md"
      >
        {adjustTargetUser && (
          <form onSubmit={handleExecuteAdjustment} className="space-y-5">
            {/* User Info Header */}
            <div className="p-3.5 rounded-xl bg-surface-subtle border border-line-strong/80 flex items-center justify-between">
              <div>
                <div className="font-semibold text-ink-primary">{adjustTargetUser.name}</div>
                <div className="text-xs text-ink-muted">
                  {adjustTargetUser.mobile} • {adjustTargetUser.email}
                </div>
              </div>
              <div className="text-right">
                <div className="text-[11px] uppercase tracking-wider text-ink-muted">Current Balance</div>
                <div className="text-lg font-bold text-brand font-mono">
                  {formatCurrency(adjustTargetUser.balance)}
                </div>
              </div>
            </div>

            {/* Action Type Toggle: CREDIT vs DEBIT */}
            <div>
              <label className="block text-xs font-semibold text-ink-secondary uppercase tracking-wider mb-2">
                Action Type
              </label>
              <div className="grid grid-cols-2 gap-3">
                <button
                  type="button"
                  onClick={() => setAdjustType('CREDIT')}
                  className={`p-3 rounded-xl border flex items-center justify-center gap-2.5 font-semibold text-sm transition-all ${
                    adjustType === 'CREDIT'
                      ? 'bg-emerald-950/40 border-emerald-500 text-emerald-300 shadow-md shadow-emerald-500/10'
                      : 'bg-surface-subtle border-line-strong text-ink-muted hover:text-ink-primary'
                  }`}
                >
                  <PlusCircle className="w-5 h-5 text-brand" />
                  <span>Credit (+ Add Funds)</span>
                </button>

                <button
                  type="button"
                  onClick={() => setAdjustType('DEBIT')}
                  className={`p-3 rounded-xl border flex items-center justify-center gap-2.5 font-semibold text-sm transition-all ${
                    adjustType === 'DEBIT'
                      ? 'bg-rose-950/40 border-rose-500 text-rose-300 shadow-md shadow-rose-500/10'
                      : 'bg-surface-subtle border-line-strong text-ink-muted hover:text-ink-primary'
                  }`}
                >
                  <MinusCircle className="w-5 h-5 text-rose-600" />
                  <span>Debit (- Deduct Funds)</span>
                </button>
              </div>
            </div>

            {/* Amount Input & Quick Chips */}
            <div>
              <label className="block text-xs font-semibold text-ink-secondary uppercase tracking-wider mb-1.5">
                Amount (INR ₹)
              </label>
              <div className="relative">
                <span className="absolute left-3.5 top-1/2 -translate-y-1/2 text-ink-muted font-bold text-base">
                  ₹
                </span>
                <input
                  type="number"
                  step="0.01"
                  min="1"
                  placeholder="0.00"
                  value={adjustAmount}
                  onChange={(e) => setAdjustAmount(e.target.value)}
                  required
                  className="w-full pl-8 pr-4 py-2.5 bg-surface-subtle border border-line-strong rounded-lg text-ink-primary font-mono text-lg font-bold focus:outline-none focus:border-blue-500 transition-colors"
                />
              </div>

              {/* Quick Preset Buttons */}
              <div className="flex gap-2 mt-2">
                {[100, 500, 1000, 2000, 5000].map((amt) => (
                  <button
                    key={amt}
                    type="button"
                    onClick={() => setAdjustAmount(amt.toString())}
                    className="px-2.5 py-1 rounded bg-surface-subtle hover:bg-surface-hover border border-line-strong text-xs font-mono text-ink-secondary transition-colors"
                  >
                    +₹{amt}
                  </button>
                ))}
              </div>
            </div>

            {/* Mandatory Reason */}
            <div>
              <label className="block text-xs font-semibold text-ink-secondary uppercase tracking-wider mb-1.5">
                Audit Reason <span className="text-rose-600">*</span>
              </label>
              <input
                type="text"
                placeholder="e.g. Offline cash collected, tournament reward, goodwill compensation"
                value={adjustReason}
                onChange={(e) => setAdjustReason(e.target.value)}
                required
                className="w-full px-3.5 py-2 bg-surface-subtle border border-line-strong rounded-lg text-sm text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-blue-500 transition-colors"
              />

              {/* Reason presets */}
              <div className="flex flex-wrap gap-1.5 mt-2">
                {[
                  'Offline Cash Received',
                  'Tournament Winning Prize',
                  'Goodwill Compensation',
                  'Dispute Resolution',
                  'Booking Overcharge Refund',
                ].map((reasonChip) => (
                  <button
                    key={reasonChip}
                    type="button"
                    onClick={() => setAdjustReason(reasonChip)}
                    className="text-[11px] px-2 py-0.5 rounded bg-surface-subtle hover:bg-surface-hover border border-line-strong/60 text-ink-muted hover:text-ink-primary transition-colors"
                  >
                    {reasonChip}
                  </button>
                ))}
              </div>
            </div>

            {/* Projected Impact Preview */}
            <div className="p-3 rounded-lg bg-surface-subtle/60/70 border border-line flex items-center justify-between text-xs">
              <span className="text-ink-muted">Balance After Adjustment:</span>
              <div className="flex items-center gap-2 font-mono">
                <span className="line-through text-ink-muted">
                  {formatCurrency(adjustTargetUser.balance)}
                </span>
                <span className="text-ink-muted">➔</span>
                <span
                  className={`font-bold text-sm ${
                    adjustType === 'CREDIT' ? 'text-brand' : 'text-amber-600'
                  }`}
                >
                  {formatCurrency(projectedBal)}
                </span>
              </div>
            </div>

            {/* Action Buttons */}
            <div className="flex justify-end gap-3 pt-2">
              <Button
                variant="outline"
                type="button"
                onClick={() => setAdjustTargetUser(null)}
                disabled={adjustSubmitting}
              >
                Cancel
              </Button>
              <Button
                variant="primary"
                type="submit"
                isLoading={adjustSubmitting}
                className={
                  adjustType === 'CREDIT'
                    ? 'bg-brand hover:bg-emerald-500'
                    : 'bg-rose-600 hover:bg-rose-500'
                }
              >
                {adjustType === 'CREDIT' ? 'Confirm Credit (+)' : 'Confirm Debit (-)'}
              </Button>
            </div>
          </form>
        )}
      </Modal>

      {/* MODAL 2: User Transaction Ledger */}
      <Modal
        isOpen={!!historyTargetUser}
        onClose={() => setHistoryTargetUser(null)}
        title={`Audit Trail: ${historyTargetUser?.name || 'User'} (${userTransactions.length} events)`}
        maxWidth="lg"
      >
        <div className="space-y-4">
          <div className="flex items-center justify-between p-3 rounded-lg bg-surface-subtle border border-line-strong/60 text-xs">
            <div>
              <span className="text-ink-muted">User ID: </span>
              <span className="font-mono text-ink-primary">{historyTargetUser?.userId}</span>
            </div>
            <div>
              <span className="text-ink-muted">Available Balance: </span>
              <span className="font-bold text-brand font-mono">
                {formatCurrency(historyTargetUser?.balance)}
              </span>
            </div>
          </div>

          {historyLoading ? (
            <div className="py-8">
              <TableSkeleton rows={4} />
            </div>
          ) : userTransactions.length === 0 ? (
            <div className="py-8 text-center text-ink-muted text-sm">
              No transactions recorded in the ledger for this user yet.
            </div>
          ) : (
            <div className="max-h-96 overflow-y-auto space-y-2 pr-1">
              {userTransactions.map((tx) => (
                <div
                  key={tx.id}
                  className="p-3 rounded-lg bg-surface-subtle/60/70 border border-line/80 flex items-center justify-between text-xs hover:border-line-strong transition-colors"
                >
                  <div className="space-y-1">
                    <div className="flex items-center gap-2">
                      <span
                        className={`px-1.5 py-0.5 rounded text-[10px] font-bold ${
                          tx.type === 'CREDIT'
                            ? 'bg-emerald-500/20 text-brand border border-emerald-500/30'
                            : 'bg-rose-500/20 text-rose-600 border border-rose-500/30'
                        }`}
                      >
                        {tx.type}
                      </span>
                      <span className="font-semibold text-ink-primary">
                        {tx.description || tx.category || 'Transaction'}
                      </span>
                    </div>

                    <div className="text-ink-muted text-[11px] flex items-center gap-3">
                      <span>{formatDate(tx.createdAt)}</span>
                      {tx.referenceType && (
                        <span>
                          Ref: <span className="font-mono text-ink-muted">{tx.referenceType}</span>
                        </span>
                      )}
                    </div>
                  </div>

                  <div className="text-right">
                    <div
                      className={`text-sm font-bold font-mono ${
                        tx.type === 'CREDIT' ? 'text-brand' : 'text-rose-600'
                      }`}
                    >
                      {tx.type === 'CREDIT' ? '+' : '-'}
                      {formatCurrency(tx.amount)}
                    </div>
                    {tx.balanceAfter !== null && (
                      <div className="text-[11px] text-ink-muted font-mono">
                        Bal: {formatCurrency(tx.balanceAfter)}
                      </div>
                    )}
                  </div>
                </div>
              ))}
            </div>
          )}

          <div className="flex justify-end pt-2">
            <Button variant="outline" size="sm" onClick={() => setHistoryTargetUser(null)}>
              Close
            </Button>
          </div>
        </div>
      </Modal>

      {/* MODAL 3: Withdrawal Details & Review */}
      <Modal
        isOpen={!!targetWithdrawal}
        onClose={() => setTargetWithdrawal(null)}
        title="Withdrawal Request Details & Review"
        maxWidth="md"
      >
        {targetWithdrawal && (
          <form onSubmit={handleProcessWithdrawal} className="space-y-4">
            <div className="p-3.5 rounded-lg bg-surface-subtle border border-line-strong/80 text-xs space-y-1.5">
              <div className="flex justify-between">
                <span className="text-ink-muted">Request ID:</span>
                <span className="font-mono text-ink-secondary">{targetWithdrawal.id}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-ink-muted">Status:</span>
                <span className="font-semibold uppercase text-amber-600">{targetWithdrawal.status}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-ink-muted">User:</span>
                <span className="font-semibold text-ink-primary">
                  {targetWithdrawal.user?.name} ({targetWithdrawal.user?.mobile || targetWithdrawal.user?.email})
                </span>
              </div>
              <div className="flex justify-between">
                <span className="text-ink-muted">Requested Amount:</span>
                <span className="font-bold text-amber-600 font-mono text-sm">
                  {formatCurrency(targetWithdrawal.amount)}
                </span>
              </div>
              <div className="flex justify-between">
                <span className="text-ink-muted">Destination:</span>
                <span className="text-ink-primary font-mono text-right">
                  {targetWithdrawal.upiId
                    ? `UPI: ${targetWithdrawal.upiId}`
                    : `${targetWithdrawal.bankName} • ${targetWithdrawal.accountNumber} (${targetWithdrawal.ifscCode})`}
                </span>
              </div>
              <div className="flex justify-between">
                <span className="text-ink-muted">Account Holder:</span>
                <span className="text-ink-primary">{targetWithdrawal.accountHolderName}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-ink-muted">Requested On:</span>
                <span className="text-ink-secondary">{formatDate(targetWithdrawal.createdAt)}</span>
              </div>
              {targetWithdrawal.payoutReference && (
                <div className="flex justify-between">
                  <span className="text-ink-muted">Payout / UTR Ref:</span>
                  <span className="font-mono text-brand">{targetWithdrawal.payoutReference}</span>
                </div>
              )}
              {targetWithdrawal.failureReason && (
                <div className="flex justify-between">
                  <span className="text-ink-muted">Rejection Reason:</span>
                  <span className="text-rose-600">{targetWithdrawal.failureReason}</span>
                </div>
              )}
            </div>

            {(targetWithdrawal.status === 'PENDING' || targetWithdrawal.status === 'PROCESSING') ? (
              <>
                <div className="grid grid-cols-2 gap-2">
                  <button
                    type="button"
                    onClick={() => setWithdrawalAction('APPROVE')}
                    className={`py-2 rounded-lg text-xs font-semibold border transition-colors ${
                      withdrawalAction === 'APPROVE'
                        ? 'bg-brand/20 border-emerald-500 text-emerald-300'
                        : 'bg-surface-subtle border-line-strong text-ink-muted'
                    }`}
                  >
                    Approve & Mark Paid
                  </button>
                  <button
                    type="button"
                    onClick={() => setWithdrawalAction('REJECT')}
                    className={`py-2 rounded-lg text-xs font-semibold border transition-colors ${
                      withdrawalAction === 'REJECT'
                        ? 'bg-rose-600/20 border-rose-500 text-rose-300'
                        : 'bg-surface-subtle border-line-strong text-ink-muted'
                    }`}
                  >
                    Reject & Restore Funds
                  </button>
                </div>

                {withdrawalAction === 'APPROVE' ? (
                  <div>
                    <label className="block text-xs font-semibold text-ink-secondary uppercase tracking-wider mb-1.5">
                      Bank / UPI UTR Reference <span className="text-rose-600">*</span>
                    </label>
                    <input
                      type="text"
                      placeholder="e.g. UTR1234567890"
                      value={withdrawalPayoutRef}
                      onChange={(e) => setWithdrawalPayoutRef(e.target.value)}
                      required
                      minLength={4}
                      className="w-full px-3 py-2 bg-surface-subtle border border-line-strong rounded-lg text-sm text-ink-primary focus:outline-none focus:border-emerald-500"
                    />
                    <p className="text-[11px] text-brand/90 mt-1">
                      Approving marks {formatCurrency(targetWithdrawal.amount)} as paid, releases the locked hold, and shows this UTR to the player.
                    </p>
                  </div>
                ) : (
                  <div>
                    <label className="block text-xs font-semibold text-ink-secondary uppercase tracking-wider mb-1.5">
                      Rejection Reason <span className="text-rose-600">*</span>
                    </label>
                    <input
                      type="text"
                      placeholder="e.g. Account number mismatch or IFSC invalid"
                      value={withdrawalFailureReason}
                      onChange={(e) => setWithdrawalFailureReason(e.target.value)}
                      required
                      className="w-full px-3 py-2 bg-surface-subtle border border-line-strong rounded-lg text-sm text-ink-primary focus:outline-none focus:border-rose-500"
                    />
                    <p className="text-[11px] text-amber-600/90 mt-1">
                      Rejection restores ₹{targetWithdrawal.amount} to the user's wallet.
                    </p>
                  </div>
                )}

                <div>
                  <label className="block text-xs font-semibold text-ink-secondary uppercase tracking-wider mb-1.5">
                    Internal Admin Note (Optional)
                  </label>
                  <input
                    type="text"
                    placeholder="Optional notes for audit logs..."
                    value={withdrawalAdminNote}
                    onChange={(e) => setWithdrawalAdminNote(e.target.value)}
                    className="w-full px-3 py-2 bg-surface-subtle border border-line-strong rounded-lg text-sm text-ink-primary focus:outline-none focus:border-blue-500"
                  />
                </div>

                <div className="flex justify-end gap-3 pt-2">
                  <Button
                    variant="outline"
                    type="button"
                    onClick={() => setTargetWithdrawal(null)}
                    disabled={withdrawalSubmitting}
                  >
                    Cancel
                  </Button>
                  <Button
                    variant="primary"
                    type="submit"
                    isLoading={withdrawalSubmitting}
                    className={
                      withdrawalAction === 'APPROVE'
                        ? 'bg-brand hover:bg-emerald-500'
                        : 'bg-rose-600 hover:bg-rose-500'
                    }
                  >
                    {withdrawalAction === 'APPROVE' ? 'Confirm Approval & Payout' : 'Confirm Rejection'}
                  </Button>
                </div>
              </>
            ) : (
              <div className="flex justify-end pt-2">
                <Button variant="outline" type="button" onClick={() => setTargetWithdrawal(null)}>
                  Close
                </Button>
              </div>
            )}
          </form>
        )}
      </Modal>
    </div>
  );
};
