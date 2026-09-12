import { api } from './api';
import { Sport } from '../types/sport';

export const sportsService = {
  async getSports() {
    const res = await api.get('/sports');
    return res.data.data;
  },

  async getSportById(id: string) {
    const res = await api.get(`/sports/${id}`);
    return res.data.data;
  },

  async createSport(data: Partial<Sport>) {
    const res = await api.post('/sports', data);
    return res.data.data;
  },

  async getGameRules(sportId?: string) {
    const params = sportId ? { sportId } : {};
    const res = await api.get('/game-rules', { params });
    return res.data.data;
  },

  async createGameRule(data: { sportId: string; title: string; description: string; ruleType: string }) {
    const res = await api.post('/game-rules', data);
    return res.data.data;
  },
};
