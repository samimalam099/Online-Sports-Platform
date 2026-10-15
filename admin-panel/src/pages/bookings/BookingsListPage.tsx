import React, { useState, useEffect } from 'react';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { EmptyState } from '../../components/common/EmptyState';
import { ConfirmModal } from '../../components/common/ConfirmModal';
import { bookingsApi } from '../../api/bookings.api';
import { CalendarCheck, DollarSign, MapPin, Clock, Filter, RefreshCw, CheckCircle, XCircle, Trash2 } from 'lucide-react';

export const BookingsListPage: React.FC = () => {
  const [bookings, setBookings] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [typeFilter, setTypeFilter] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [meta, setMeta] = useState({ page: 1, limit: 20, total: 0, totalPages: 1 });
  const [updatingId, setUpdatingId] = useState<string | null>(null);
  const [targetDeleteBooking, setTargetDeleteBooking] = useState<any | null>(null);
  const [deleteConfirmOpen, setDeleteConfirmOpen] = useState(false);
  const [deleteLoading, setDeleteLoading] = useState(false);

  const fetchBookings = async () => {
    setLoading(true);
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
      await bookingsApi.updateBookingStatus(id, status);
      fetchBookings();
    } catch (err) {
      console.error('Failed to update booking status:', err);
    } finally {
      setUpdatingId(null);
    }
  };

  const handleDeleteBooking = async () => {
    if (!targetDeleteBooking) return;
    const idToDelete = targetDeleteBooking.id;
    setDeleteLoading(true);
    try {
      await bookingsApi.deleteBooking(idToDelete);
      setDeleteConfirmOpen(false);
      setTargetDeleteBooking(null);
      setBookings((prev) => prev.filter((b) => b.id !== idToDelete));
      fetchBookings();
    } catch (err: any) {
      if (err.response?.status === 404) {
        setDeleteConfirmOpen(false);
        setTargetDeleteBooking(null);
        setBookings((prev) => prev.filter((b) => b.id !== idToDelete));
        fetchBookings();
      } else {
        console.error('Failed to delete booking:', err);
        alert(err.response?.data?.message || err.message || 'Failed to delete booking');
      }
    } finally {
      setDeleteLoading(false);
    }
  };

  const totalRevenue = bookings.reduce((sum, b) => sum + (b.amount || 0), 0);

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Booking Management</h2>
          <p className="text-xs text-slate-400 mt-1">Ground slots & Academy session bookings administration.</p>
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
            <p className="text-xs text-slate-400 font-medium">Filtered Revenue</p>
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
            <p className="text-xs text-slate-400 font-medium">Session Bookings</p>
            <p className="text-2xl font-bold text-slate-100 mt-0.5">
              {bookings.filter((b) => b.bookingType === 'ACADEMY_SESSION').length}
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
            <option value="ACADEMY_SESSION">Academy Session</option>
            <option value="MEMBERSHIP">Membership</option>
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
        ) : bookings.length === 0 ? (
          <EmptyState
            icon={<CalendarCheck className="w-10 h-10 text-slate-600" />}
            title="No Bookings Found"
            description="No ground or session bookings match your selected filters."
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
                      <p>{new Date(b.bookingDate).toLocaleDateString()}</p>
                      <p className="text-[11px] text-slate-500">{b.startTime} - {b.endTime}</p>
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
                        {b.status !== 'CONFIRMED' && (
                          <button
                            onClick={() => handleUpdateStatus(b.id, 'CONFIRMED')}
                            disabled={updatingId === b.id}
                            className="px-2.5 py-1 bg-emerald-600/10 hover:bg-emerald-600/20 text-emerald-400 border border-emerald-500/20 rounded-md transition-colors flex items-center gap-1 text-[11px]"
                          >
                            <CheckCircle className="w-3 h-3" /> Confirm
                          </button>
                        )}
                        {b.status !== 'CANCELLED' && (
                          <button
                            onClick={() => handleUpdateStatus(b.id, 'CANCELLED')}
                            disabled={updatingId === b.id}
                            className="px-2.5 py-1 bg-amber-600/10 hover:bg-amber-600/20 text-amber-400 border border-amber-500/20 rounded-md transition-colors flex items-center gap-1 text-[11px]"
                          >
                            <XCircle className="w-3 h-3" /> Cancel
                          </button>
                        )}
                        <button
                          onClick={() => {
                            setTargetDeleteBooking(b);
                            setDeleteConfirmOpen(true);
                          }}
                          disabled={updatingId === b.id}
                          className="px-2.5 py-1 bg-rose-600/10 hover:bg-rose-600/20 text-rose-400 border border-rose-500/20 rounded-md transition-colors flex items-center gap-1 text-[11px]"
                          title="Delete Booking"
                        >
                          <Trash2 className="w-3 h-3" /> Delete
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>

      {/* Delete Booking Confirmation Modal */}
      <ConfirmModal
        isOpen={deleteConfirmOpen}
        onClose={() => setDeleteConfirmOpen(false)}
        onConfirm={handleDeleteBooking}
        title="Delete Booking Permanently"
        message={`Are you sure you want to delete this booking (${targetDeleteBooking?.title || 'Booking'})? This will remove the booking slot record.`}
        confirmText="Delete Booking"
        confirmVariant="danger"
        isLoading={deleteLoading}
      />
    </div>
  );
};
