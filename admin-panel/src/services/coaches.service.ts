import { api } from './api';
import { Coach } from '../types/coach';

export const coachesService = {
  async getCoaches(params?: {
    search?: string;
    city?: string;
    verified?: string;
    isAvailable?: string;
    page?: number;
    limit?: number;
  }) {
    const res = await api.get('/coaches', { params });
    return res.data;
  },

  async getCoachById(id: string) {
    const res = await api.get(`/coaches/${id}`);
    return res.data.data;
  },

  async updateVerification(id: string, status: 'APPROVED' | 'REJECTED') {
    const res = await api.patch(`/coaches/${id}/verify`, { status });
    return res.data.data;
  },
};
