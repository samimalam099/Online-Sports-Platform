import { api } from './axios';

export const bookingsApi = {
  async getBookings(params?: {
    bookingType?: string;
    status?: string;
    page?: number;
    limit?: number;
  }) {
    const res = await api.get('/admin/bookings', { params });
    const payload = res.data.data || res.data;
    return {
      data: Array.isArray(payload?.data) ? payload.data : Array.isArray(payload) ? payload : [],
      meta: payload?.meta || { page: 1, limit: 20, total: 0, totalPages: 1 },
    };
  },

  async updateBookingStatus(id: string, status: string, reason?: string) {
    const res = await api.patch(`/admin/bookings/${id}/status`, { status, reason });
    return res.data.data?.data || res.data.data || res.data;
  },

  async getCancellationQuote(id: string) {
    const res = await api.post(`/bookings/${id}/cancellation-quote`);
    return res.data.data?.data || res.data.data || res.data;
  },
};
