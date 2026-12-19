import React, { useState } from 'react';
import { adminService } from '../../services/admin.service';
import { AuditLog } from '../../types/audit';
import { useDebouncedValue } from '../../hooks/useDebouncedValue';
import { useStaleSafeFetch } from '../../hooks/useStaleSafeFetch';
import { PageHeader } from '../../components/common/PageHeader';
import { FilterToolbar } from '../../components/common/FilterToolbar';
import { DataTable, DataTableColumn } from '../../components/common/DataTable';
import { StatusBadge } from '../../components/common/StatusBadge';
import { Pagination } from '../../components/common/Pagination';
import { Button } from '../../components/common/Button';
import { formatDateTime } from '../../utils/formatters';
import { RefreshCw } from 'lucide-react';

export const AuditLogsPage: React.FC = () => {
  const [search, setSearch] = useState('');
  const debouncedSearch = useDebouncedValue(search, 300);
  const [page, setPage] = useState(1);
  const limit = 20;

  const { data, loading, isRefreshing, error, refresh } = useStaleSafeFetch<{
    items: AuditLog[];
    meta: { page: number; limit: number; total: number; totalPages: number };
  }>(
    async () => {
      const res = await adminService.getAuditLogs({
        search: debouncedSearch.trim() || undefined,
        page,
        limit,
      });
      return {
        items: Array.isArray(res.data) ? res.data : [],
        meta: res.meta || { page, limit, total: 0, totalPages: 1 },
      };
    },
    [page, debouncedSearch],
  );

  const logs = data?.items || [];
  const meta = data?.meta || { page, limit, total: 0, totalPages: 1 };

  const columns: DataTableColumn<AuditLog>[] = [
    {
      key: 'admin',
      header: 'Administrator',
      render: (l) => <span className="font-medium text-ink-primary">{l.admin?.name || 'Admin'}</span>,
    },
    {
      key: 'action',
      header: 'Action',
      render: (l) => <StatusBadge status={l.action} />,
    },
    {
      key: 'resource',
      header: 'Resource',
      render: (l) => <span className="text-ink-secondary">{l.resourceType}</span>,
    },
    {
      key: 'metadata',
      header: 'Metadata',
      render: (l) => (
        <span className="text-ink-muted font-mono text-[11px] block max-w-xs truncate">
          {JSON.stringify(l.metadata)}
        </span>
      ),
    },
    {
      key: 'createdAt',
      header: 'Timestamp',
      align: 'right',
      render: (l) => <span className="text-ink-muted tabular-nums">{formatDateTime(l.createdAt)}</span>,
    },
  ];

  return (
    <div className="space-y-4">
      <PageHeader
        title="Audit Trail"
        subtitle="Immutable record of administrator actions and financial/system modifications."
        actions={
          <Button variant="secondary" size="sm" onClick={refresh} disabled={isRefreshing} className="gap-1.5">
            <RefreshCw className={`w-3.5 h-3.5 ${isRefreshing ? 'animate-spin' : ''}`} />
            Refresh
          </Button>
        }
      />

      <FilterToolbar
        searchValue={search}
        onSearchChange={(val) => {
          setSearch(val);
          setPage(1);
        }}
        searchPlaceholder="Search action, resource, or administrator..."
        hasActiveFilters={Boolean(search)}
        onClearFilters={() => {
          setSearch('');
          setPage(1);
        }}
      />

      {error && !data ? (
        <div className="p-4 bg-rose-500/10 border border-rose-500/20 rounded-xl flex items-center justify-between text-xs text-rose-600 dark:text-rose-400">
          <span>{error}</span>
          <Button variant="outline" size="sm" onClick={refresh}>Retry</Button>
        </div>
      ) : (
        <DataTable
          columns={columns}
          data={logs}
          keyExtractor={(l) => l.id}
          loading={loading}
          isRefreshing={isRefreshing}
          emptyTitle="No audit logs recorded"
          emptyDescription="Admin actions like status updates, approvals, and adjustments will appear here."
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
