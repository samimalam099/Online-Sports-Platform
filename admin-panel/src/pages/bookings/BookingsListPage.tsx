import React, { useState, useEffect } from 'react';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { EmptyState } from '../../components/common/EmptyState';
import { bookingsApi } from '../../api/bookings.api';
import { CalendarCheck, DollarSign, MapPin, Clock, Filter, RefreshCw, CheckCircle, XCircle } from 'lucide-react';

export const BookingsListPage: React.FC = () => {
  const [bookings, setBookings] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [typeFilter, setTypeFilter] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [meta, setMeta] = useState({ page: 1, limit: 20, total: 0, totalPages: 1 });
  const [updatingId, setUpdatingId] = useState<string | null>(null);
  const [loadError, setLoadError] = useState<string | null>(null);

  const fetchBookings = async () => {
    setLoading(true);
    setLoadError(null);
    try {
      const res = await bookingsApi.getBookings({
        bookingType: typeFilter || undefined,
        status: statusFilter || undefined,
        page: meta.page,
        limit: meta.limit,
      });
      setBookings(Array.isArray(res.data) ? res.data : []);
      setMeta(res.meta || { page: 1, limit: 20, total: 0, totalPages: 1 });
    } catch (err) {
      console.error('Failed to load bookings:', err);
      setLoadError('Failed to load bookings. Please retry.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchBookings();
  }, [meta.page, typeFilter, statusFilter]);

  const handleUpdateStatus = async (id: string, status: string) => {
    setUpdatingId(id);
    try {
      if (status === 'CANCELLED') {
        const quote = await bookingsApi.getCancellationQuote(id);
        const refund = Number(quote.refundAmountRupees || 0);
        const policy = quote.applicableRule || 'standard cancellation policy';
        const prompt = `Cancel this booking under ${policy}? Eligible refund: ₹${refund.toFixed(2)} (${quote.refundPercentage || 0}%).`;
        if (!window.confirm(prompt)) return;
      }
      await bookingsApi.updateBookingStatus(
        id,
        status,
        status === 'CANCELLED' ? 'Cancelled by administrator' : undefined,
      );
      await fetchBookings();
    } catch (err: any) {
      console.error('Failed to update booking status:', err);
      window.alert(err.response?.data?.message || 'Failed to update booking status.');
    } finally {
      setUpdatingId(null);
    }
  };

  const totalRevenue = bookings.reduce((sum, b) => sum + (b.amount || 0), 0);

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Booking Management</h2>
          <p className="text-xs text-slate-400 mt-1">Ground and coach bookings; academy memberships are shown separately.</p>
        </div>
        <button
          onClick={fetchBookings}
          className="px-3 py-1.5 bg-slate-800 hover:bg-slate-700 text-slate-200 text-xs font-medium rounded-lg transition-colors flex items-center gap-2"
        >
          <RefreshCw className="w-3.5 h-3.5" /> Refresh Data
        </button>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <Card className="p-5 flex items-center gap-4">
          <div className="p-3 bg-blue-600/10 text-blue-500 rounded-xl border border-blue-500/20">
            <CalendarCheck className="w-6 h-6" />
          </div>
          <div>
            <p className="text-xs text-slate-400 font-medium">Total Bookings</p>
            <p className="text-2xl font-bold text-slate-100 mt-0.5">{meta.total || bookings.length}</p>
          </div>
        </Card>

        <Card className="p-5 flex items-center gap-4">
          <div className="p-3 bg-emerald-600/10 text-emerald-500 rounded-xl border border-emerald-500/20">
            <DollarSign className="w-6 h-6" />
          </div>
          <div>
            <p className="text-xs text-slate-400 font-medium">Current Page Amount</p>
            <p className="text-2xl font-bold text-emerald-400 mt-0.5">₹{totalRevenue.toLocaleString()}</p>
          </div>
        </Card>

        <Card className="p-5 flex items-center gap-4">
          <div className="p-3 bg-purple-600/10 text-purple-500 rounded-xl border border-purple-500/20">
            <MapPin className="w-6 h-6" />
          </div>
          <div>
            <p className="text-xs text-slate-400 font-medium">Ground Bookings</p>
            <p className="text-2xl font-bold text-slate-100 mt-0.5">
              {bookings.filter((b) => b.bookingType === 'GROUND').length}
            </p>
          </div>
        </Card>

        <Card className="p-5 flex items-center gap-4">
          <div className="p-3 bg-amber-600/10 text-amber-500 rounded-xl border border-amber-500/20">
            <Clock className="w-6 h-6" />
          </div>
          <div>
            <p className="text-xs text-slate-400 font-medium">Academy Memberships</p>
            <p className="text-2xl font-bold text-slate-100 mt-0.5">
              {bookings.filter((b) => b.bookingType === 'ACADEMY_MEMBERSHIP').length}
            </p>
          </div>
        </Card>
      </div>

      <Card>
        <div className="p-4 border-b border-slate-800 flex flex-wrap items-center gap-3">
          <div className="flex items-center gap-2 text-xs font-semibold text-slate-400 uppercase tracking-wider">
            <Filter className="w-3.5 h-3.5" /> Filters:
          </div>
          <select
            value={typeFilter}
            onChange={(e) => {
              setTypeFilter(e.target.value);
              setMeta((prev) => ({ ...prev, page: 1 }));
            }}
            className="bg-slate-950 border border-slate-800 text-xs text-slate-200 rounded-lg px-3 py-1.5 focus:outline-none focus:border-blue-500"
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
              setMeta((prev) => ({ ...prev, page: 1 }));
            }}
            className="bg-slate-950 border border-slate-800 text-xs text-slate-200 rounded-lg px-3 py-1.5 focus:outline-none focus:border-blue-500"
          >
            <option value="">All Statuses</option>
            <option value="CONFIRMED">Confirmed</option>
            <option value="PENDING">Pending</option>
            <option value="COMPLETED">Completed</option>
            <option value="CANCELLED">Cancelled</option>
          </select>
        </div>

        {loading ? (
          <div className="p-12 text-center text-xs text-slate-400">Loading bookings from database...</div>
        ) : loadError ? (
          <div className="p-12 text-center text-xs text-rose-400">{loadError}</div>
        ) : bookings.length === 0 ? (
          <EmptyState
            icon={<CalendarCheck className="w-10 h-10 text-slate-600" />}
            title="No Bookings Found"
            description="No bookings match your selected filters."
          />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="border-b border-slate-800 text-[11px] font-semibold text-slate-400 uppercase tracking-wider bg-slate-900/50">
                  <th className="px-4 py-3">Title & Venue</th>
                  <th className="px-4 py-3">Customer</th>
                  <th className="px-4 py-3">Booking Type</th>
                  <th className="px-4 py-3">Date & Slot</th>
                  <th className="px-4 py-3">Amount</th>
                  <th className="px-4 py-3">Status</th>
                  <th className="px-4 py-3">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60 text-xs">
                {bookings.map((b) => (
                  <tr key={b.id} className="hover:bg-slate-800/40 transition-colors">
                    <td className="px-4 py-3.5">
                      <p className="font-semibold text-slate-100">{b.title}</p>
                      <p className="text-[11px] text-slate-400">{b.venueName || b.city || 'Playxera Arena'}</p>
                    </td>
                    <td className="px-4 py-3.5">
                      <p className="text-slate-200">{b.user?.name || 'System Admin'}</p>
                      <p className="text-[11px] text-slate-500">{b.user?.email}</p>
                    </td>
                    <td className="px-4 py-3.5">
                      <Badge variant={b.bookingType === 'GROUND' ? 'info' : 'neutral'}>
                        {b.bookingType}
                      </Badge>
                    </td>
                    <td className="px-4 py-3.5 text-xs text-slate-300">
                      <p>{b.bookingDate ? new Date(b.bookingDate).toLocaleDateString() : '—'}</p>
                      {b.startTime && b.endTime ? (
                        <p className="text-[11px] text-slate-500">{b.startTime} - {b.endTime}</p>
                      ) : b.bookingType === 'ACADEMY_MEMBERSHIP' ? (
                        <p className="text-[11px] text-slate-500">Membership joined</p>
                      ) : null}
                    </td>
                    <td className="px-4 py-3.5 text-xs font-semibold text-emerald-400">
                      ₹{b.amount}
                    </td>
                    <td className="px-4 py-3.5">
                      <Badge
                        variant={
                          b.status === 'CONFIRMED'
                            ? 'success'
                            : b.status === 'PENDING'
                            ? 'warning'
                            : b.status === 'COMPLETED'
                            ? 'info'
                            : 'danger'
                        }
                      >
                        {b.status}
                      </Badge>
                    </td>
                    <td className="px-4 py-3.5 text-xs">
                      <div className="flex items-center gap-2">
                        {b.bookingType !== 'ACADEMY_MEMBERSHIP' && b.status === 'PENDING' && (
                          <button
                            onClick={() => handleUpdateStatus(b.id, 'CONFIRMED')}
                            disabled={updatingId === b.id}
                            className="px-2.5 py-1 bg-emerald-600/10 hover:bg-emerald-600/20 text-emerald-400 border border-emerald-500/20 rounded-md transition-colors flex items-center gap-1 text-[11px]"
                          >
                            <CheckCircle className="w-3 h-3" /> Confirm
                          </button>
                        )}
                        {b.bookingType !== 'ACADEMY_MEMBERSHIP' && !['CANCELLED', 'COMPLETED', 'REJECTED'].includes(b.status) && (
                          <button
                            onClick={() => handleUpdateStatus(b.id, 'CANCELLED')}
                            disabled={updatingId === b.id}
                            className="px-2.5 py-1 bg-amber-600/10 hover:bg-amber-600/20 text-amber-400 border border-amber-500/20 rounded-md transition-colors flex items-center gap-1 text-[11px]"
                          >
                            <XCircle className="w-3 h-3" /> Cancel
                          </button>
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

      <div className="flex items-center justify-between text-xs text-slate-400">
        <span>
          {meta.total === 0 ? 'No records' : `Page ${meta.page} of ${meta.totalPages} · ${meta.total} records`}
          {meta.total > 0 && ' · Amount above is for this page only'}
        </span>
        <div className="flex gap-2">
          <button
            type="button"
            disabled={meta.page <= 1 || loading}
            onClick={() => setMeta((prev) => ({ ...prev, page: prev.page - 1 }))}
            className="rounded border border-slate-700 px-3 py-1.5 disabled:opacity-40"
          >
            Previous
          </button>
          <button
            type="button"
            disabled={meta.page >= meta.totalPages || loading}
            onClick={() => setMeta((prev) => ({ ...prev, page: prev.page + 1 }))}
            className="rounded border border-slate-700 px-3 py-1.5 disabled:opacity-40"
          >
            Next
          </button>
        </div>
      </div>
    </div>
  );
};
