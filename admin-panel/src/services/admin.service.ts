import { api } from './api';
import { User, Role } from '../types/user';
import { AuditLog } from '../types/audit';

export const adminService = {
  async getDashboardStats() {
    const res = await api.get('/admin/dashboard/stats');
    return res.data.data;
  },

  async getDashboardAnalytics() {
    const res = await api.get('/admin/dashboard/analytics');
    return res.data.data;
  },

  async getUsers(params: {
    search?: string;
    role?: Role;
    isActive?: boolean;
    page?: number;
    limit?: number;
  }) {
    const res = await api.get('/admin/users', { params });
    return res.data;
  },

  async getUserById(id: string) {
    const res = await api.get(`/admin/users/${id}`);
    return res.data.data;
  },

  async updateUserStatus(id: string, isActive: boolean) {
    const res = await api.patch(`/admin/users/${id}/status`, { isActive });
    return res.data.data;
  },

  async updateUserRole(id: string, role: Role) {
    const res = await api.patch(`/admin/users/${id}/role`, { role });
    return res.data.data;
  },

  async getAuditLogs(params: {
    search?: string;
    resourceType?: string;
    page?: number;
    limit?: number;
  }) {
    const res = await api.get('/admin/audit-logs', { params });
    return res.data;
  },

  async broadcastNotification(data: {
    title: string;
    message: string;
    targetRole?: Role;
    sportId?: string;
  }) {
    const res = await api.post('/admin/notifications/broadcast', data);
    return res.data;
  },
};
