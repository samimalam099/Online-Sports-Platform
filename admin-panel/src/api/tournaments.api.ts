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

  async getTournamentRegistrations(id: string) {
    const res = await api.get(`/tournaments/${id}/registrations`);
    return res.data.data || res.data;
  },

  async getTournamentFixtures(id: string) {
    const res = await api.get(`/tournaments/${id}/fixtures`);
    return res.data.data || res.data;
  },

  async getTournamentStandings(id: string) {
    const res = await api.get(`/tournaments/${id}/standings`);
    return res.data.data || res.data;
  },

  async updateRegistrationStatus(id: string, registrationId: string, status: string, rejectionReason?: string) {
    const res = await api.patch(`/tournaments/${id}/registrations/${registrationId}`, { status, rejectionReason });
    return res.data.data || res.data;
  },

  async generateFixtures(id: string) {
    const res = await api.post(`/tournaments/${id}/generate-fixtures`);
    return res.data.data || res.data;
  },

  async createCustomFixture(id: string, data: {
    teamAName: string;
    teamBName: string;
    scheduledAt?: string;
    venue?: string;
    roundOrGroup?: string;
  }) {
    const res = await api.post(`/tournaments/${id}/custom-fixture`, data);
    return res.data.data || res.data;
  },

  async updateTournamentStatus(id: string, status: string) {
    const res = await api.patch(`/tournaments/${id}/status`, { status });
    return res.data.data || res.data;
  },
};
