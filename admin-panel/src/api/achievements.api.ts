import { api } from './axios';

export const achievementsApi = {
  async getAchievements(sportId?: string) {
    const params = sportId ? { sportId } : {};
    const res = await api.get('/achievements', { params });
    return res.data.data;
  },

  async createAchievement(data: {
    sportId?: string;
    name: string;
    description: string;
    criteriaType: string;
    criteriaValue: number;
    icon?: string;
  }) {
    const res = await api.post('/achievements', data);
    return res.data.data;
  },
};
