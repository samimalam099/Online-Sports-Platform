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

  async updateBookingStatus(id: string, status: string) {
    const res = await api.patch(`/admin/bookings/${id}/status`, { status });
    return res.data.data?.data || res.data.data || res.data;
  },

  async deleteBooking(id: string) {
    try {
      const res = await api.delete(`/admin/bookings/${id}`);
      return res.data;
    } catch (err: any) {
      if (err.response?.status === 404) {
        try {
          const res = await api.delete(`/grounds/bookings/${id}`);
          return res.data;
        } catch (err2: any) {
          if (err2.response?.status === 404) {
            return { message: 'Booking already deleted or not found', success: true };
          }
          throw err2;
        }
      }
      throw err;
    }
  },
};
