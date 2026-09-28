import { api } from './axios';

export const matchesApi = {
  async getMatches(params?: {
    sportId?: string;
    city?: string;
    status?: string;
    matchType?: string;
    search?: string;
    page?: number;
    limit?: number;
  }) {
    const res = await api.get('/admin/matches', { params });
    const payload = res.data.data || res.data;
    return {
      data: Array.isArray(payload?.data) ? payload.data : Array.isArray(payload) ? payload : [],
      meta: payload?.meta || { page: 1, limit: 20, total: 0, totalPages: 1 },
    };
  },

  async getMatchById(id: string) {
    const res = await api.get(`/admin/matches/${id}`);
    return res.data.data?.data || res.data.data || res.data;
  },

  async updateMatchStatus(id: string, status: string) {
    const res = await api.patch(`/admin/matches/${id}/status`, { status });
    return res.data;
  },

  async deleteMatch(id: string) {
    const res = await api.delete(`/admin/matches/${id}`);
    return res.data;
  },
};
