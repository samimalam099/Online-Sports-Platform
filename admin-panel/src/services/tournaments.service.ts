import { api } from './api';

export const tournamentsService = {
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

  async getFixtures(tournamentId: string) {
    const res = await api.get(`/tournaments/${tournamentId}/fixtures`);
    return res.data.data;
  },

  async getStandings(tournamentId: string) {
    const res = await api.get(`/tournaments/${tournamentId}/standings`);
    return res.data.data;
  },
};
