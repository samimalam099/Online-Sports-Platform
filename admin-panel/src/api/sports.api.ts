import { api } from './axios';
import { Sport } from '../types/sport';

export const sportsApi = {
  async getSports(): Promise<Sport[]> {
    const extractArray = (raw: any): Sport[] => {
      if (Array.isArray(raw)) return raw;
      if (Array.isArray(raw?.data)) return raw.data;
      if (Array.isArray(raw?.sports)) return raw.sports;
      if (Array.isArray(raw?.items)) return raw.items;
      if (Array.isArray(raw?.data?.data)) return raw.data.data;
      if (Array.isArray(raw?.data?.sports)) return raw.data.sports;
      if (Array.isArray(raw?.data?.items)) return raw.data.items;
      return [];
    };

    try {
      const res = await api.get('/admin/sports');
      const list = extractArray(res.data?.data ?? res.data);
      if (list.length > 0) return list;
    } catch (_) {}

    const fallback = await api.get('/sports', { params: { limit: 100 } });
    return extractArray(fallback.data?.data ?? fallback.data);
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
