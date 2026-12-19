import React, { Suspense, lazy } from 'react';
import { adminService } from '../../services/admin.service';
import { useStaleSafeFetch } from '../../hooks/useStaleSafeFetch';
import { PageHeader } from '../../components/common/PageHeader';
import { Card } from '../../components/common/Card';
import { Button } from '../../components/common/Button';
import { Skeleton } from '../../components/common/Skeleton';
import { RefreshCw } from 'lucide-react';

const LazyPieDistributionChart = lazy(() =>
  import('../../components/charts/Charts').then((m) => ({ default: m.PieDistributionChart })),
);
const LazyBarActivityChart = lazy(() =>
  import('../../components/charts/Charts').then((m) => ({ default: m.BarActivityChart })),
);

export const ReportsPage: React.FC = () => {
  const { data: analytics, loading, isRefreshing, error, refresh } = useStaleSafeFetch<any>(
    () => adminService.getDashboardAnalytics(),
    [],
  );

  const renderChart = (
    items: any[] | undefined,
    valueKey: 'value' | 'count',
    kind: 'pie' | 'bar',
    emptyText: string,
  ) => {
    if (loading && !analytics) return <Skeleton className="h-60 w-full rounded-lg" />;
    if (error && !analytics) {
      return (
        <div className="h-60 flex flex-col items-center justify-center gap-2 text-xs text-ink-muted">
          <span>Analytics unavailable</span>
          <Button variant="outline" size="sm" onClick={refresh}>Retry</Button>
        </div>
      );
    }
    const hasData = Array.isArray(items) && items.some((d) => Number(d[valueKey]) > 0);
    if (!hasData) {
      return <div className="h-60 flex items-center justify-center text-xs text-ink-muted">{emptyText}</div>;
    }
    return (
      <Suspense fallback={<Skeleton className="h-60 w-full rounded-lg" />}>
        {kind === 'pie' ? (
          <LazyPieDistributionChart data={items!} />
        ) : (
          <LazyBarActivityChart data={items!} />
        )}
      </Suspense>
    );
  };

  return (
    <div className="space-y-4">
      <PageHeader
        title="Reports & Analytics"
        subtitle="Platform telemetry and breakdown across users, matches, tournaments, and academies."
        actions={
          <Button variant="secondary" size="sm" onClick={refresh} disabled={isRefreshing} className="gap-1.5">
            <RefreshCw className={`w-3.5 h-3.5 ${isRefreshing ? 'animate-spin' : ''}`} />
            Refresh
          </Button>
        }
      />

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        <Card title="User Demographics & Roles">
          {renderChart(analytics?.roleDistribution, 'value', 'pie', 'No user demographic data yet.')}
        </Card>
        <Card title="Match Lifecycle Breakdown">
          {renderChart(analytics?.matchDistribution, 'count', 'bar', 'No match activity data yet.')}
        </Card>
        <Card title="Tournament Status Overview">
          {renderChart(analytics?.tournamentDistribution, 'count', 'bar', 'No tournament data yet.')}
        </Card>
        <Card title="Academy Moderation Overview">
          {renderChart(analytics?.academyDistribution, 'value', 'pie', 'No academy moderation data yet.')}
        </Card>
      </div>
    </div>
  );
};
