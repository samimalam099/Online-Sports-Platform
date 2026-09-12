import { api } from './axios';
import { Sport } from '../types/sport';

export const sportsApi = {
  async getSports() {
    const res = await api.get('/admin/sports');
    const payload = res.data.data || res.data;
    return Array.isArray(payload?.data) ? payload.data : Array.isArray(payload) ? payload : [];
  },

  async getSportById(id: string) {
    const res = await api.get(`/admin/sports/${id}`);
    return res.data.data?.data || res.data.data || res.data;
  },

  async createSport(data: Partial<Sport>) {
    const res = await api.post('/admin/sports', data);
    return res.data.data?.data || res.data.data || res.data;
  },

  async getGameRules(sportId?: string) {
    if (!sportId) return [];
    try {
      const res = await api.get(`/sports/${sportId}/rules`);
      const payload = res.data.data || res.data;
      return Array.isArray(payload?.data) ? payload.data : Array.isArray(payload) ? payload : [];
    } catch {
      return [];
    }
  },

  async createGameRule(data: { sportId: string; title: string; description: string; ruleType: string }) {
    const res = await api.post(`/sports/${data.sportId}/rules`, data);
    return res.data.data?.data || res.data.data || res.data;
  },
};
