import { api } from './axios';

export const achievementsApi = {
  async getAchievements(sportId?: string) {
    const params = sportId ? { sportId } : {};
    const res = await api.get('/admin/achievements', { params });
    const payload = res.data.data || res.data;
    return Array.isArray(payload?.data) ? payload.data : Array.isArray(payload) ? payload : [];
  },

  async createAchievement(data: {
    sportId?: string;
    name: string;
    description: string;
    criteriaType: string;
    criteriaValue: number;
    icon?: string;
  }) {
    const res = await api.post('/admin/achievements', data);
    return res.data.data?.data || res.data.data || res.data;
  },
};
