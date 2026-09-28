import { api } from './axios';

export const coachesApi = {
  async getCoaches(params?: {
    search?: string;
    city?: string;
    verified?: string;
    isAvailable?: string;
    page?: number;
    limit?: number;
  }) {
    const res = await api.get('/admin/coaches', { params });
    const payload = res.data.data || res.data;
    return {
      data: Array.isArray(payload?.data) ? payload.data : Array.isArray(payload) ? payload : [],
      meta: payload?.meta || { page: 1, limit: 20, total: 0, totalPages: 1 },
    };
  },

  async getCoachById(id: string) {
    const res = await api.get(`/admin/coaches/${id}`);
    return res.data.data?.data || res.data.data || res.data;
  },

  async updateVerification(id: string, status: 'APPROVED' | 'REJECTED') {
    const res = await api.patch(`/admin/coaches/${id}/verify`, { status });
    return res.data.data?.data || res.data.data || res.data;
  },

  async createCoach(data: {
    specialization: string;
    bio?: string;
    experienceYears?: number;
    city?: string;
    state?: string;
    hourlyRate?: number;
  }) {
    const res = await api.post('/coaches', data);
    return res.data;
  },
};
