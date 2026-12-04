import { api } from './axios';

export interface AdminGround {
  id: string;
  name: string;
  googlePlaceId?: string | null;
  slug?: string;
  groundType?: string;
  address?: string;
  city?: string;
  state?: string;
  country?: string;
  latitude?: number;
  longitude?: number;
  sports?: string[];
  facilities?: string[];
  images?: string[];
  pricePerHour?: number;
  weekendPrice?: number;
  peakHourPrice?: number;
  openingTime?: string;
  closingTime?: string;
  contactPhone?: string;
  contactEmail?: string;
  description?: string;
  verificationStatus: 'PENDING_VERIFICATION' | 'VERIFIED' | 'REJECTED' | 'SUSPENDED';
  isVerified: boolean;
  rejectionReason?: string;
  suspensionReason?: string;
  createdAt: string;
  updatedAt: string;
  owner?: {
    id: string;
    name: string;
    email: string;
    mobile: string;
  };
}

export interface CreateGroundInput {
  name: string;
  city: string;
  state?: string;
  address?: string;
  latitude?: number;
  longitude?: number;
  groundType?: string;
  pricePerHour: number;
  sports?: string[];
  ownerId?: string;
  googlePlaceId?: string;
}

export const groundsApi = {
  async getVerificationRequests(params?: { status?: string }) {
    const res = await api.get('/admin/grounds/verification-requests', { params });
    const payload = res.data.data?.data || res.data.data || res.data;
    return Array.isArray(payload) ? (payload as AdminGround[]) : [];
  },

  async verifyGround(id: string) {
    const res = await api.patch(`/admin/grounds/${id}/verify`);
    return res.data;
  },

  async rejectGround(id: string, reason?: string) {
    const res = await api.patch(`/admin/grounds/${id}/reject`, { reason });
    return res.data;
  },

  async suspendGround(id: string, reason?: string) {
    const res = await api.patch(`/admin/grounds/${id}/suspend`, { reason });
    return res.data;
  },

  async restoreGround(id: string) {
    const res = await api.patch(`/admin/grounds/${id}/restore`);
    return res.data;
  },

  async deleteGround(id: string) {
    const res = await api.delete(`/grounds/${id}`);
    return res.data;
  },

  async createGround(data: CreateGroundInput) {
    const res = await api.post('/grounds', data);
    return res.data;
  },
};
