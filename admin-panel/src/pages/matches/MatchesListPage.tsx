import React, { useState } from 'react';
import { matchesService } from '../../services/matches.service';
import { Match } from '../../types/match';
import { useToast } from '../../context/ToastContext';
import { useStaleSafeFetch } from '../../hooks/useStaleSafeFetch';
import { PageHeader } from '../../components/common/PageHeader';
import { FilterToolbar } from '../../components/common/FilterToolbar';
import { DataTable, DataTableColumn } from '../../components/common/DataTable';
import { StatusBadge } from '../../components/common/StatusBadge';
import { Pagination } from '../../components/common/Pagination';
import { Button } from '../../components/common/Button';
import { formatDate } from '../../utils/formatters';
import { Trash2, CheckCircle2, RefreshCw } from 'lucide-react';

export const MatchesListPage: React.FC = () => {
  const { toast, confirm } = useToast();
  const [statusFilter, setStatusFilter] = useState('');
  const [page, setPage] = useState(1);
  const [updatingId, setUpdatingId] = useState<string | null>(null);
  const limit = 15;

  const { data, loading, isRefreshing, error, refresh } = useStaleSafeFetch<{
    items: Match[];
    meta: { page: number; limit: number; total: number; totalPages: number };
  }>(
    async () => {
      const res = await matchesService.getMatches({
        status: statusFilter || undefined,
        page,
        limit,
      });
      return {
        items: Array.isArray(res.data) ? res.data : [],
        meta: res.meta || { page, limit, total: 0, totalPages: 1 },
      };
    },
    [page, statusFilter],
  );

  const matches = data?.items || [];
  const meta = data?.meta || { page, limit, total: 0, totalPages: 1 };

  const handleStatusChange = async (matchId: string, newStatus: string) => {
    setUpdatingId(matchId);
    try {
      await matchesService.updateMatchStatus(matchId, newStatus);
      toast.success(`Match status updated to ${newStatus}`);
      await refresh();
    } catch {
      toast.error('Failed to update match status.');
    } finally {
      setUpdatingId(null);
    }
  };

  const handleDeleteMatch = async (matchId: string, title: string) => {
    const ok = await confirm({
      title: 'Delete Match',
      message: `Are you sure you want to delete match "${title}"? This action cannot be undone.`,
      confirmText: 'Delete Match',
      confirmVariant: 'danger',
    });
    if (!ok) return;

    setUpdatingId(matchId);
    try {
      await matchesService.deleteMatch(matchId);
      toast.success('Match deleted.');
      await refresh();
    } catch {
      toast.error('Failed to delete match.');
    } finally {
      setUpdatingId(null);
    }
  };

  const columns: DataTableColumn<Match>[] = [
    {
      key: 'title',
      header: 'Match',
      render: (m) => <span className="font-medium text-ink-primary">{m.title}</span>,
    },
    {
      key: 'sport',
      header: 'Sport',
      render: (m) => <span className="text-ink-muted">{m.sport?.name || 'General'}</span>,
    },
    {
      key: 'schedule',
      header: 'Schedule',
      render: (m) => <span className="tabular-nums text-ink-secondary">{formatDate(m.scheduledAt)}</span>,
    },
    {
      key: 'venue',
      header: 'Venue',
      render: (m) => <span className="text-ink-muted">{m.venue || m.city || 'TBD'}</span>,
    },
    {
      key: 'status',
      header: 'Status',
      render: (m) => <StatusBadge status={m.status} />,
    },
    {
      key: 'actions',
      header: 'Actions',
      align: 'right',
      render: (m) => (
        <div className="flex items-center justify-end gap-2">
          {m.status === 'LIVE' && (
            <Button
              variant="outline"
              size="sm"
              disabled={updatingId === m.id}
              onClick={() => handleStatusChange(m.id, 'COMPLETED')}
              className="gap-1 text-brand border-brand/30 hover:bg-brand-soft"
            >
              <CheckCircle2 className="w-3.5 h-3.5" /> Complete
            </Button>
          )}
          <select
            value={m.status}
            disabled={updatingId === m.id}
            onChange={(e) => handleStatusChange(m.id, e.target.value)}
            aria-label={`Change status for ${m.title}`}
            className="bg-surface-subtle border border-line rounded-lg px-2 py-1 text-[11px] text-ink-primary outline-none focus:border-brand"
          >
            <option value="REGISTRATION_OPEN">Open</option>
            <option value="UPCOMING">Upcoming</option>
            <option value="LIVE">Live</option>
            <option value="COMPLETED">Completed</option>
            <option value="CANCELLED">Cancelled</option>
          </select>
          <button
            type="button"
            onClick={() => handleDeleteMatch(m.id, m.title)}
            disabled={updatingId === m.id}
            title="Delete Match"
            aria-label={`Delete ${m.title}`}
            className="p-1.5 text-ink-muted hover:text-rose-600 dark:hover:text-rose-400 hover:bg-rose-500/10 rounded-lg transition-colors"
          >
            <Trash2 className="w-4 h-4" />
          </button>
        </div>
      ),
    },
  ];

  return (
    <div className="space-y-4">
      <PageHeader
        title="Matches"
        subtitle="Audit platform matches, schedules, status transitions, and records."
        actions={
          <Button variant="secondary" size="sm" onClick={refresh} disabled={isRefreshing} className="gap-1.5">
            <RefreshCw className={`w-3.5 h-3.5 ${isRefreshing ? 'animate-spin' : ''}`} />
            Refresh
          </Button>
        }
      />

      <FilterToolbar
        hasActiveFilters={Boolean(statusFilter)}
        onClearFilters={() => {
          setStatusFilter('');
          setPage(1);
        }}
        filters={
          <select
            value={statusFilter}
            onChange={(e) => {
              setStatusFilter(e.target.value);
              setPage(1);
            }}
            aria-label="Filter by match status"
            className="bg-surface-subtle/60 border border-line rounded-lg px-2.5 py-1.5 text-xs text-ink-primary outline-none focus:border-brand"
          >
            <option value="">All Match Statuses</option>
            <option value="REGISTRATION_OPEN">Registration Open</option>
            <option value="UPCOMING">Upcoming</option>
            <option value="LIVE">Live</option>
            <option value="COMPLETED">Completed</option>
            <option value="CANCELLED">Cancelled</option>
          </select>
        }
      />

      {error && !data ? (
        <div className="p-4 bg-rose-500/10 border border-rose-500/20 rounded-xl flex items-center justify-between text-xs text-rose-600 dark:text-rose-400">
          <span>{error}</span>
          <Button variant="outline" size="sm" onClick={refresh}>Retry</Button>
        </div>
      ) : (
        <DataTable
          columns={columns}
          data={matches}
          keyExtractor={(m) => m.id}
          loading={loading}
          isRefreshing={isRefreshing}
          emptyTitle="No matches found"
          emptyDescription="Try selecting a different status filter."
          footer={
            <Pagination
              page={meta.page}
              totalPages={meta.totalPages}
              total={meta.total}
              limit={meta.limit}
              onPageChange={setPage}
            />
          }
        />
      )}
    </div>
  );
};
