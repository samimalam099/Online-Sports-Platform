import { api } from './axios';

export const academiesApi = {
  async getAcademies(params?: {
    search?: string;
    city?: string;
    verified?: string;
    sportId?: string;
    page?: number;
    limit?: number;
  }) {
    const res = await api.get('/academies', { params });
    return res.data;
  },

  async getAcademyById(id: string) {
    const res = await api.get(`/academies/${id}`);
    return res.data.data;
  },

  async updateVerification(id: string, status: 'APPROVED' | 'REJECTED') {
    const res = await api.patch(`/academies/${id}/verify`, { status });
    return res.data.data;
  },
};
