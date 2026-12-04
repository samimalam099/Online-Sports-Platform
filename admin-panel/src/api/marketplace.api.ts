import { api } from './axios';

export const marketplaceApi = {
  async getProducts(params?: {
    category?: string;
    status?: string;
    page?: number;
    limit?: number;
  }) {
    const res = await api.get('/admin/marketplace/products', { params });
    const payload = res.data.data || res.data;
    return {
      data: Array.isArray(payload?.data) ? payload.data : Array.isArray(payload) ? payload : [],
      meta: payload?.meta || { page: 1, limit: 20, total: 0, totalPages: 1 },
    };
  },

  async uploadProductImage(file: File): Promise<{ url: string; filename: string }> {
    const formData = new FormData();
    formData.append('file', file);
    const res = await api.post('/admin/marketplace/upload', formData, {
      headers: {
        'Content-Type': 'multipart/form-data',
      },
    });
    return res.data.data || res.data;
  },

  async createProduct(data: {
    name: string;
    category: string;
    price: number;
    stock: number;
    imageUrl?: string;
    description?: string;
  }) {
    const res = await api.post('/admin/marketplace/products', data);
    return res.data.data?.data || res.data.data || res.data;
  },

  async deleteProduct(id: string) {
    const res = await api.delete(`/admin/marketplace/products/${id}`);
    return res.data.data?.data || res.data.data || res.data;
  },

  async getOrders(params?: {
    status?: string;
    page?: number;
    limit?: number;
  }) {
    const res = await api.get('/admin/marketplace/orders', { params });
    const payload = res.data.data || res.data;
    return {
      data: Array.isArray(payload?.data) ? payload.data : Array.isArray(payload) ? payload : [],
      meta: payload?.meta || { page: 1, limit: 20, total: 0, totalPages: 1 },
    };
  },

  async updateOrderStatus(
    orderId: string,
    status: string,
    courierName?: string,
    trackingNumber?: string,
  ) {
    const res = await api.patch(`/admin/marketplace/orders/${orderId}/status`, {
      status,
      courierName,
      trackingNumber,
    });
    return res.data.data || res.data;
  },

  async cancelOrder(orderId: string, reason: string) {
    const res = await api.post(`/admin/marketplace/orders/${orderId}/cancel`, { reason });
    return res.data.data || res.data;
  },
};
