import { api } from './api';

export const matchesService = {
  async getMatches(params?: {
    sportId?: string;
    city?: string;
    status?: string;
    matchType?: string;
    search?: string;
    page?: number;
    limit?: number;
  }) {
    const res = await api.get('/matches', { params });
    return res.data;
  },

  async getMatchById(id: string) {
    const res = await api.get(`/matches/${id}`);
    return res.data.data;
  },
};
