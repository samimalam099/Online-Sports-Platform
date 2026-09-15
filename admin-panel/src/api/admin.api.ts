import { api } from './axios';
import { Role, UserQueryParams } from '../types/user';

export const adminApi = {
  async getDashboardStats() {
    const res = await api.get('/admin/dashboard/stats');
    return res.data.data?.data || res.data.data || res.data;
  },

  async getDashboardAnalytics() {
    const res = await api.get('/admin/dashboard/analytics');
    return res.data.data?.data || res.data.data || res.data;
  },

  async getUserStats() {
    const res = await api.get('/admin/users/stats');
    return res.data.data?.data || res.data.data || res.data;
  },

  async getUsers(params: UserQueryParams) {
    const res = await api.get('/admin/users', { params });
    const payload = res.data.data || res.data;
    return {
      data: Array.isArray(payload?.data) ? payload.data : Array.isArray(payload) ? payload : [],
      meta: payload?.meta || { page: 1, limit: 20, total: 0, totalPages: 1 },
    };
  },

  async getUserById(id: string) {
    const res = await api.get(`/admin/users/${id}`);
    return res.data.data?.data || res.data.data || res.data;
  },

  async updateUserStatus(id: string, isActive: boolean) {
    const res = await api.patch(`/admin/users/${id}/status`, { isActive });
    return res.data.data?.data || res.data.data || res.data;
  },

  async updateUserRole(id: string, role: Role) {
    const res = await api.patch(`/admin/users/${id}/role`, { role });
    return res.data.data?.data || res.data.data || res.data;
  },

  async deleteUser(id: string) {
    const res = await api.delete(`/admin/users/${id}`);
    return res.data.data?.data || res.data.data || res.data;
  },

  async getAuditLogs(params: {
    search?: string;
    resourceType?: string;
    page?: number;
    limit?: number;
  }) {
    const res = await api.get('/admin/audit-logs', { params });
    const payload = res.data.data || res.data;
    return {
      data: Array.isArray(payload?.data) ? payload.data : Array.isArray(payload) ? payload : [],
      meta: payload?.meta || { page: 1, limit: 20, total: 0, totalPages: 1 },
    };
  },

  async broadcastNotification(data: {
    title: string;
    message: string;
    targetRole?: Role;
    sportId?: string;
  }) {
    const res = await api.post('/admin/notifications/broadcast', data);
    return res.data.data?.data || res.data.data || res.data;
  },
};
