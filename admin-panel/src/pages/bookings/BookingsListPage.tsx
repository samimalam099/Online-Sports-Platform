import React, { useState } from 'react';
import { bookingsApi } from '../../api/bookings.api';
import { useToast } from '../../context/ToastContext';
import { useStaleSafeFetch } from '../../hooks/useStaleSafeFetch';
import { PageHeader } from '../../components/common/PageHeader';
import { MetricSummary } from '../../components/common/MetricSummary';
import { FilterToolbar } from '../../components/common/FilterToolbar';
import { DataTable, DataTableColumn } from '../../components/common/DataTable';
import { StatusBadge } from '../../components/common/StatusBadge';
import { Pagination } from '../../components/common/Pagination';
import { Button } from '../../components/common/Button';
import { formatDate, formatINR, formatCount } from '../../utils/formatters';
import { RefreshCw, CheckCircle, XCircle } from 'lucide-react';

export const BookingsListPage: React.FC = () => {
  const { toast, confirm } = useToast();
  const [typeFilter, setTypeFilter] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [page, setPage] = useState(1);
  const [updatingId, setUpdatingId] = useState<string | null>(null);
  const limit = 20;

  const { data, loading, isRefreshing, error, refresh } = useStaleSafeFetch<{
    items: any[];
    meta: { page: number; limit: number; total: number; totalPages: number };
  }>(
    async () => {
      const res = await bookingsApi.getBookings({
        bookingType: typeFilter || undefined,
        status: statusFilter || undefined,
        page,
        limit,
      });
      return {
        items: Array.isArray(res.data) ? res.data : [],
        meta: res.meta || { page, limit, total: 0, totalPages: 1 },
      };
    },
    [page, typeFilter, statusFilter],
  );

  const bookings = data?.items || [];
  const meta = data?.meta || { page, limit, total: 0, totalPages: 1 };

  const handleUpdateStatus = async (id: string, status: string) => {
    setUpdatingId(id);
    try {
      if (status === 'CANCELLED') {
        const quote = await bookingsApi.getCancellationQuote(id);
        const refund = Number(quote.refundAmountRupees || 0);
        const policy = quote.applicableRule || 'standard cancellation policy';
        const prompt = `Cancel this booking under ${policy}? Eligible refund: ${formatINR(refund)} (${quote.refundPercentage || 0}%).`;
        const ok = await confirm({
          title: 'Cancel Booking',
          message: prompt,
          confirmText: 'Cancel Booking',
          confirmVariant: 'danger',
        });
        if (!ok) return;
      }
      await bookingsApi.updateBookingStatus(
        id,
        status,
        status === 'CANCELLED' ? 'Cancelled by administrator' : undefined,
      );
      toast.success(`Booking status updated to ${status}`);
      await refresh();
    } catch (err: any) {
      toast.error(err.response?.data?.message || 'Failed to update booking status.');
    } finally {
      setUpdatingId(null);
    }
  };

  const pageRevenue = bookings.reduce((sum, b) => sum + Number(b.amount || 0), 0);

  const columns: DataTableColumn<any>[] = [
    {
      key: 'title',
      header: 'Booking & Venue',
      render: (b) => (
        <div>
          <div className="font-medium text-ink-primary">{b.title}</div>
          <div className="text-[11px] text-ink-muted">{b.venueName || b.city || 'PlayXera Arena'}</div>
        </div>
      ),
    },
    {
      key: 'customer',
      header: 'Customer',
      render: (b) => (
        <div>
          <div className="text-ink-primary">{b.user?.name || 'System Admin'}</div>
          <div className="text-[11px] text-ink-muted">{b.user?.email || '—'}</div>
        </div>
      ),
    },
    {
      key: 'type',
      header: 'Type',
      render: (b) => <StatusBadge status={b.bookingType} />,
    },
    {
      key: 'slot',
      header: 'Date & Slot',
      render: (b) => (
        <div>
          <div className="tabular-nums text-ink-primary">{formatDate(b.bookingDate)}</div>
          <div className="text-[11px] text-ink-muted tabular-nums">
            {b.startTime && b.endTime
              ? `${b.startTime} - ${b.endTime}`
              : b.bookingType === 'ACADEMY_MEMBERSHIP'
                ? 'Membership joined'
                : '—'}
          </div>
        </div>
      ),
    },
    {
      key: 'amount',
      header: 'Amount',
      align: 'right',
      render: (b) => (
        <span className="font-semibold tabular-nums text-brand">
          {formatINR(b.amount)}
        </span>
      ),
    },
    {
      key: 'status',
      header: 'Status',
      render: (b) => <StatusBadge status={b.status} />,
    },
    {
      key: 'actions',
      header: 'Actions',
      align: 'right',
      render: (b) => (
        <div className="flex items-center justify-end gap-1.5">
          {b.bookingType !== 'ACADEMY_MEMBERSHIP' && b.status === 'PENDING' && (
            <Button
              variant="outline"
              size="sm"
              disabled={updatingId === b.id}
              onClick={() => handleUpdateStatus(b.id, 'CONFIRMED')}
              className="gap-1 text-brand border-brand/30 hover:bg-brand-soft"
            >
              <CheckCircle className="w-3 h-3" /> Confirm
            </Button>
          )}
          {b.bookingType !== 'ACADEMY_MEMBERSHIP' &&
            !['CANCELLED', 'COMPLETED', 'REJECTED'].includes(b.status) && (
              <Button
                variant="outline"
                size="sm"
                disabled={updatingId === b.id}
                onClick={() => handleUpdateStatus(b.id, 'CANCELLED')}
                className="gap-1 text-amber-600 dark:text-amber-400 border-amber-500/30 hover:bg-amber-500/10"
              >
                <XCircle className="w-3 h-3" /> Cancel
              </Button>
            )}
        </div>
      ),
    },
  ];

  return (
    <div className="space-y-4">
      <PageHeader
        title="Bookings"
        subtitle="Ground reservations, coach sessions, and academy memberships."
        actions={
          <Button variant="secondary" size="sm" onClick={refresh} disabled={isRefreshing} className="gap-1.5">
            <RefreshCw className={`w-3.5 h-3.5 ${isRefreshing ? 'animate-spin' : ''}`} />
            Refresh
          </Button>
        }
      />

      <MetricSummary
        loading={loading && !data}
        columns={4}
        items={[
          { label: 'Total Records', value: error ? null : formatCount(meta.total) },
          { label: 'Page Volume', value: error ? null : formatINR(pageRevenue), tone: 'brand' },
          {
            label: 'Ground Bookings (Page)',
            value: error ? null : formatCount(bookings.filter((b) => b.bookingType === 'GROUND').length),
          },
          {
            label: 'Academy Memberships (Page)',
            value: error
              ? null
              : formatCount(bookings.filter((b) => b.bookingType === 'ACADEMY_MEMBERSHIP').length),
          },
        ]}
      />

      <FilterToolbar
        hasActiveFilters={Boolean(typeFilter || statusFilter)}
        onClearFilters={() => {
          setTypeFilter('');
          setStatusFilter('');
          setPage(1);
        }}
        filters={
          <>
            <select
              value={typeFilter}
              onChange={(e) => {
                setTypeFilter(e.target.value);
                setPage(1);
              }}
              aria-label="Filter by booking type"
              className="bg-surface-subtle/60 border border-line text-xs text-ink-primary rounded-lg px-2.5 py-1.5 outline-none focus:border-brand"
            >
              <option value="">All Booking Types</option>
              <option value="GROUND">Ground Booking</option>
              <option value="COACH">Coach Booking</option>
              <option value="ACADEMY_MEMBERSHIP">Academy Membership</option>
            </select>

            <select
              value={statusFilter}
              onChange={(e) => {
                setStatusFilter(e.target.value);
                setPage(1);
              }}
              aria-label="Filter by booking status"
              className="bg-surface-subtle/60 border border-line text-xs text-ink-primary rounded-lg px-2.5 py-1.5 outline-none focus:border-brand"
            >
              <option value="">All Statuses</option>
              <option value="CONFIRMED">Confirmed</option>
              <option value="PENDING">Pending</option>
              <option value="COMPLETED">Completed</option>
              <option value="CANCELLED">Cancelled</option>
            </select>
          </>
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
          data={bookings}
          keyExtractor={(b) => b.id}
          loading={loading}
          isRefreshing={isRefreshing}
          emptyTitle="No bookings found"
          emptyDescription="No bookings match your selected filters."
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
