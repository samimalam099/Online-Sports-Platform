import { api } from './axios';

export const tournamentsApi = {
  async getTournaments(params?: {
    sportId?: string;
    city?: string;
    status?: string;
    format?: string;
    search?: string;
    page?: number;
    limit?: number;
  }) {
    const res = await api.get('/admin/tournaments', { params });
    const payload = res.data.data || res.data;
    return {
      data: Array.isArray(payload?.data) ? payload.data : Array.isArray(payload) ? payload : [],
      meta: payload?.meta || { page: 1, limit: 20, total: 0, totalPages: 1 },
    };
  },

  async getTournamentById(id: string) {
    const res = await api.get(`/admin/tournaments/${id}`);
    return res.data.data?.data || res.data.data || res.data;
  },
};
