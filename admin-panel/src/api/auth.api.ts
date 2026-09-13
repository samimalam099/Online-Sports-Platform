import { api } from './axios';

export interface RegisterPayload {
  name: string;
  email?: string;
  mobile?: string;
  password: string;
  role: 'PLAYER' | 'ORGANIZER' | 'COACH';
  organizationName?: string;
  specialization?: string;
  city?: string;
  state?: string;
  country?: string;
}

export const authApi = {
  async login(identifier: string, password: string) {
    const res = await api.post('/auth/login', { identifier, password });
    return res.data;
  },

  async register(payload: RegisterPayload) {
    const res = await api.post('/auth/register', payload);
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

