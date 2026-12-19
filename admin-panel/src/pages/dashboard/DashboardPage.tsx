import React, { Suspense, lazy } from 'react';
import { useNavigate } from 'react-router-dom';
import { adminService } from '../../services/admin.service';
import { walletService } from '../../services/wallet.service';
import { WalletSummary } from '../../types/wallet';
import { useStaleSafeFetch } from '../../hooks/useStaleSafeFetch';
import { PageHeader } from '../../components/common/PageHeader';
import { MetricSummary } from '../../components/common/MetricSummary';
import { DataTable, DataTableColumn } from '../../components/common/DataTable';
import { StatusBadge } from '../../components/common/StatusBadge';
import { Card } from '../../components/common/Card';
import { Button } from '../../components/common/Button';
import { Skeleton } from '../../components/common/Skeleton';
import { formatCount, formatDate, formatINR } from '../../utils/formatters';
import {
  AlertCircle,
  RefreshCw,
  ArrowRight,
  Clock,
  Wallet,
  Building2,
  Landmark,
} from 'lucide-react';

const LazyPieDistributionChart = lazy(() =>
  import('../../components/charts/Charts').then((m) => ({ default: m.PieDistributionChart })),
);
const LazyBarActivityChart = lazy(() =>
  import('../../components/charts/Charts').then((m) => ({ default: m.BarActivityChart })),
);

interface RecentUserRow {
  id: string;
  name: string;
  email: string;
  role: string;
  createdAt: string;
}

export const DashboardPage: React.FC = () => {
  const navigate = useNavigate();

  const statsState = useStaleSafeFetch<any>(
    () => adminService.getDashboardStats(),
    [],
  );

  const analyticsState = useStaleSafeFetch<any>(
    () => adminService.getDashboardAnalytics(),
    [],
  );

  const walletState = useStaleSafeFetch<WalletSummary>(
    () => walletService.getSummary(),
    [],
  );

  const handleRefreshAll = () => {
    statsState.refresh();
    analyticsState.refresh();
    walletState.refresh();
  };

  const isAnyRefreshing =
    statsState.isRefreshing || analyticsState.isRefreshing || walletState.isRefreshing;

  const overview = statsState.data?.overview;
  const recentUsers: RecentUserRow[] = statsState.data?.recentUsers || [];
  const walletSummary = walletState.data;

  const roleData: { name: string; value: number }[] = analyticsState.data?.roleDistribution || [];
  const matchData: { status: string; count: number }[] = analyticsState.data?.matchDistribution || [];
  const hasMeaningfulRoleData = roleData.some((d) => Number(d.value) > 0);
  const hasMeaningfulMatchData = matchData.some((d) => Number(d.count) > 0);

  const pendingVerifications = overview?.pendingVerificationRequests;
  const pendingWithdrawals = walletSummary?.pendingWithdrawalCount;

  const recentUserColumns: DataTableColumn<RecentUserRow>[] = [
    {
      key: 'name',
      header: 'User',
      render: (u) => <span className="font-medium text-ink-primary">{u.name}</span>,
    },
    {
      key: 'email',
      header: 'Email',
      render: (u) => <span className="text-ink-muted">{u.email}</span>,
    },
    {
      key: 'role',
      header: 'Role',
      render: (u) => <StatusBadge status={u.role} />,
    },
    {
      key: 'createdAt',
      header: 'Registered',
      align: 'right',
      render: (u) => <span className="text-ink-muted tabular-nums">{formatDate(u.createdAt)}</span>,
    },
  ];

  return (
    <div className="space-y-5">
      <PageHeader
        title="Operations Overview"
        subtitle="Live platform telemetry, pending moderation queues, and financial controls."
        actions={
          <Button
            variant="secondary"
            size="sm"
            onClick={handleRefreshAll}
            disabled={isAnyRefreshing}
            className="gap-1.5"
          >
            <RefreshCw className={`w-3.5 h-3.5 ${isAnyRefreshing ? 'animate-spin' : ''}`} />
            {isAnyRefreshing ? 'Refreshing...' : 'Refresh'}
          </Button>
        }
      />

      {/* Priority Operational Queue */}
      <section aria-label="Pending Administrative Actions" className="grid grid-cols-1 md:grid-cols-3 gap-3">
        <button
          type="button"
          onClick={() => navigate('/academies?verified=false')}
          className="flex items-center justify-between gap-3 p-3.5 bg-surface border border-line hover:border-brand/50 rounded-xl text-left transition-colors group"
        >
          <div className="flex items-center gap-3 min-w-0">
            <div className="p-2 rounded-lg bg-amber-500/10 text-amber-600 dark:text-amber-400 shrink-0">
              <Building2 className="w-4 h-4" />
            </div>
            <div className="min-w-0">
              <div className="text-xs font-semibold text-ink-primary truncate">Pending Verifications</div>
              <div className="text-[11px] text-ink-muted truncate">
                {statsState.loading && !overview
                  ? 'Loading...'
                  : statsState.error
                    ? 'Unavailable'
                    : `${formatCount(pendingVerifications)} awaiting review`}
              </div>
            </div>
          </div>
          <ArrowRight className="w-4 h-4 text-ink-muted group-hover:text-brand shrink-0 transition-colors" />
        </button>

        <button
          type="button"
          onClick={() => navigate('/wallets?tab=withdrawals')}
          className="flex items-center justify-between gap-3 p-3.5 bg-surface border border-line hover:border-brand/50 rounded-xl text-left transition-colors group"
        >
          <div className="flex items-center gap-3 min-w-0">
            <div className="p-2 rounded-lg bg-indigo-500/10 text-accent shrink-0">
              <Clock className="w-4 h-4" />
            </div>
            <div className="min-w-0">
              <div className="text-xs font-semibold text-ink-primary truncate">Withdrawal Approvals</div>
              <div className="text-[11px] text-ink-muted truncate tabular-nums">
                {walletState.loading && !walletSummary
                  ? 'Loading...'
                  : walletState.error
                    ? 'Unavailable'
                    : `${formatCount(pendingWithdrawals)} pending (${formatINR(walletSummary?.pendingWithdrawalAmount)})`}
              </div>
            </div>
          </div>
          <ArrowRight className="w-4 h-4 text-ink-muted group-hover:text-brand shrink-0 transition-colors" />
        </button>

        <button
          type="button"
          onClick={() => navigate('/grounds')}
          className="flex items-center justify-between gap-3 p-3.5 bg-surface border border-line hover:border-brand/50 rounded-xl text-left transition-colors group"
        >
          <div className="flex items-center gap-3 min-w-0">
            <div className="p-2 rounded-lg bg-brand-soft text-brand shrink-0">
              <Landmark className="w-4 h-4" />
            </div>
            <div className="min-w-0">
              <div className="text-xs font-semibold text-ink-primary truncate">Venue &amp; Booking Ops</div>
              <div className="text-[11px] text-ink-muted truncate">Manage grounds, turfs &amp; bookings</div>
            </div>
          </div>
          <ArrowRight className="w-4 h-4 text-ink-muted group-hover:text-brand shrink-0 transition-colors" />
        </button>
      </section>

      {/* Platform Activity Summary (Independent Section) */}
      <section aria-label="Platform Metrics" className="space-y-2">
        {statsState.error && !statsState.data && (
          <div className="p-3 bg-rose-500/10 border border-rose-500/20 rounded-xl flex items-center justify-between text-xs text-rose-600 dark:text-rose-400">
            <div className="flex items-center gap-2">
              <AlertCircle className="w-4 h-4 shrink-0" />
              <span>Platform metrics unavailable: {statsState.error}</span>
            </div>
            <Button variant="outline" size="sm" onClick={statsState.refresh}>
              Retry
            </Button>
          </div>
        )}
        <MetricSummary
          loading={statsState.loading && !statsState.data}
          columns={4}
          items={[
            {
              label: 'Total Users',
              value: overview ? formatCount(overview.totalUsers) : null,
              hint: overview ? `${formatCount(overview.activeUsers)} active` : undefined,
              onClick: () => navigate('/users'),
            },
            {
              label: 'Athletes & Players',
              value: overview ? formatCount(overview.totalPlayers) : null,
              onClick: () => navigate('/users?role=PLAYER'),
            },
            {
              label: 'Academies',
              value: overview ? formatCount(overview.totalAcademies) : null,
              hint: overview ? `${formatCount(overview.pendingVerificationRequests)} pending` : undefined,
              onClick: () => navigate('/academies'),
            },
            {
              label: 'Coaches',
              value: overview ? formatCount(overview.totalCoaches) : null,
              onClick: () => navigate('/coaches'),
            },
            {
              label: 'Sports Catalog',
              value: overview ? formatCount(overview.totalSports) : null,
              onClick: () => navigate('/sports'),
            },
            {
              label: 'Matches',
              value: overview ? formatCount(overview.totalMatches) : null,
              onClick: () => navigate('/matches'),
            },
            {
              label: 'Tournaments',
              value: overview ? formatCount(overview.totalTournaments) : null,
              onClick: () => navigate('/tournaments'),
            },
            {
              label: 'Pending Reviews',
              value: overview ? formatCount(overview.pendingVerificationRequests) : null,
              tone: (overview?.pendingVerificationRequests || 0) > 0 ? 'warning' : 'default',
              onClick: () => navigate('/academies?verified=false'),
            },
          ]}
        />
      </section>

      {/* Financial Metrics (Independent Section) */}
      <section aria-label="Financial Summary" className="space-y-2.5">
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-2">
            <Wallet className="w-4 h-4 text-brand" />
            <h2 className="text-xs font-semibold uppercase tracking-wider text-ink-muted">
              Financial &amp; Wallet Summary
            </h2>
          </div>
          <Button variant="ghost" size="sm" onClick={() => navigate('/wallets')} className="gap-1">
            Open Wallets <ArrowRight className="w-3.5 h-3.5" />
          </Button>
        </div>

        {walletState.error && !walletState.data && (
          <div className="p-3 bg-rose-500/10 border border-rose-500/20 rounded-xl flex items-center justify-between text-xs text-rose-600 dark:text-rose-400">
            <div className="flex items-center gap-2">
              <AlertCircle className="w-4 h-4 shrink-0" />
              <span>Financial summary unavailable: {walletState.error}</span>
            </div>
            <Button variant="outline" size="sm" onClick={walletState.refresh}>
              Retry
            </Button>
          </div>
        )}

        <MetricSummary
          loading={walletState.loading && !walletState.data}
          columns={4}
          items={[
            {
              label: 'User Wallet Liability',
              value: walletSummary ? formatINR(walletSummary.totalBalanceLiability) : null,
              hint: walletSummary ? `${formatCount(walletSummary.totalWallets)} wallets` : undefined,
              tone: 'brand',
              onClick: () => navigate('/wallets'),
            },
            {
              label: 'Lifetime Top-Ups',
              value: walletSummary ? formatINR(walletSummary.totalMoneyAdded) : null,
              tone: 'accent',
              onClick: () => navigate('/wallets'),
            },
            {
              label: 'Platform Turnover',
              value: walletSummary ? formatINR(walletSummary.totalMoneySpent) : null,
              onClick: () => navigate('/wallets'),
            },
            {
              label: 'Pending Withdrawals',
              value: walletSummary ? formatINR(walletSummary.pendingWithdrawalAmount) : null,
              hint: walletSummary ? `${formatCount(walletSummary.pendingWithdrawalCount)} requests` : undefined,
              tone: (walletSummary?.pendingWithdrawalCount || 0) > 0 ? 'warning' : 'default',
              onClick: () => navigate('/wallets?tab=withdrawals'),
            },
          ]}
        />
      </section>

      {/* Analytics Charts (Rendered only when meaningful data exists) */}
      <section aria-label="Platform Analytics" className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        <Card title="User Role Distribution" subtitle="Account breakdown by role">
          {analyticsState.loading && !analyticsState.data ? (
            <Skeleton className="h-60 w-full rounded-lg" />
          ) : analyticsState.error && !analyticsState.data ? (
            <div className="h-60 flex flex-col items-center justify-center gap-2 text-xs text-ink-muted">
              <span>Analytics unavailable</span>
              <Button variant="outline" size="sm" onClick={analyticsState.refresh}>
                Retry
              </Button>
            </div>
          ) : !hasMeaningfulRoleData ? (
            <div className="h-60 flex items-center justify-center text-xs text-ink-muted">
              No user distribution records to visualize yet.
            </div>
          ) : (
            <Suspense fallback={<Skeleton className="h-60 w-full rounded-lg" />}>
              <LazyPieDistributionChart data={roleData} />
            </Suspense>
          )}
        </Card>

        <Card title="Match Lifecycle Activity" subtitle="Matches grouped by current status">
          {analyticsState.loading && !analyticsState.data ? (
            <Skeleton className="h-60 w-full rounded-lg" />
          ) : analyticsState.error && !analyticsState.data ? (
            <div className="h-60 flex flex-col items-center justify-center gap-2 text-xs text-ink-muted">
              <span>Analytics unavailable</span>
              <Button variant="outline" size="sm" onClick={analyticsState.refresh}>
                Retry
              </Button>
            </div>
          ) : !hasMeaningfulMatchData ? (
            <div className="h-60 flex items-center justify-center text-xs text-ink-muted">
              No match activity records to visualize yet.
            </div>
          ) : (
            <Suspense fallback={<Skeleton className="h-60 w-full rounded-lg" />}>
              <LazyBarActivityChart data={matchData} />
            </Suspense>
          )}
        </Card>
      </section>

      {/* Recent Registrations */}
      <section aria-label="Recent Registrations" className="space-y-2.5">
        <div className="flex items-center justify-between">
          <h2 className="text-xs font-semibold uppercase tracking-wider text-ink-muted">
            Recent Registrations
          </h2>
          <Button variant="ghost" size="sm" onClick={() => navigate('/users')} className="gap-1">
            View All Users <ArrowRight className="w-3.5 h-3.5" />
          </Button>
        </div>
        <DataTable
          columns={recentUserColumns}
          data={recentUsers}
          keyExtractor={(u) => u.id}
          loading={statsState.loading && !statsState.data}
          isRefreshing={statsState.isRefreshing}
          skeletonRows={5}
          emptyTitle="No recent registrations"
          emptyDescription="New user signups will appear here."
          onRowClick={(u) => navigate(`/users/${u.id}`)}
        />
      </section>
    </div>
  );
};
