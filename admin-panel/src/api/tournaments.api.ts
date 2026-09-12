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
    const res = await api.get('/tournaments', { params });
    return res.data;
  },

  async getTournamentById(id: string) {
    const res = await api.get(`/tournaments/${id}`);
    return res.data.data;
  },
};
