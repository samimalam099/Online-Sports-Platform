import { api } from './axios';

export interface CreateAcademyInput {
  academyName: string;
  city?: string;
  state?: string;
  address?: string;
  description?: string;
}

export const academiesApi = {
  async getAcademies(params?: {
    search?: string;
    city?: string;
    verified?: string;
    sportId?: string;
    page?: number;
    limit?: number;
  }) {
    const res = await api.get('/admin/academies', { params });
    const body = res.data;
    let items: any[] = [];
    let meta = { page: 1, limit: 20, total: 0, totalPages: 1 };

    if (body) {
      if (Array.isArray(body)) {
        items = body;
        meta.total = items.length;
      } else if (Array.isArray(body.data)) {
        items = body.data;
        meta = body.meta || { page: 1, limit: 20, total: items.length, totalPages: 1 };
      } else if (body.data && typeof body.data === 'object') {
        const nested = body.data;
        if (Array.isArray(nested.data)) {
          items = nested.data;
          meta = nested.meta || { page: 1, limit: 20, total: items.length, totalPages: 1 };
        }
      }
    }

    return { data: items, meta };
  },

  async getAcademyById(id: string) {
    const res = await api.get(`/admin/academies/${id}`);
    return res.data.data?.data || res.data.data || res.data;
  },

  async updateVerification(id: string, status: 'APPROVED' | 'REJECTED') {
    const res = await api.patch(`/admin/academies/${id}/verify`, { status });
    return res.data.data?.data || res.data.data || res.data;
  },

  async deleteAcademy(id: string) {
    const res = await api.delete(`/academies/${id}`);
    return res.data;
  },

  async createAcademy(data: CreateAcademyInput) {
    const res = await api.post('/academies', data);
    return res.data;
  },
};
