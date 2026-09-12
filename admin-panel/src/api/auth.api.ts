import { api } from './axios';

export const authApi = {
  async login(identifier: string, password: string) {
    const res = await api.post('/auth/login', { identifier, password });
    return res.data;
  },

  async logout(refreshToken?: string) {
    if (!refreshToken) return;
    const res = await api.post('/auth/logout', { refreshToken });
    return res.data;
  },

  async getMe() {
    const res = await api.get('/auth/me');
    return res.data;
  },
};
