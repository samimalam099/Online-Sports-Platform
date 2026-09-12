import { api } from './axios';

export const academiesApi = {
  async getAcademies(params?: {
    search?: string;
    city?: string;
    verified?: string;
    sportId?: string;
    page?: number;
    limit?: number;
  }) {
    const res = await api.get('/admin/academies', { params });
    const payload = res.data.data || res.data;
    return {
      data: Array.isArray(payload?.data) ? payload.data : Array.isArray(payload) ? payload : [],
      meta: payload?.meta || { page: 1, limit: 20, total: 0, totalPages: 1 },
    };
  },

  async getAcademyById(id: string) {
    const res = await api.get(`/admin/academies/${id}`);
    return res.data.data?.data || res.data.data || res.data;
  },

  async updateVerification(id: string, status: 'APPROVED' | 'REJECTED') {
    const res = await api.patch(`/admin/academies/${id}/verify`, { status });
    return res.data.data?.data || res.data.data || res.data;
  },
};
