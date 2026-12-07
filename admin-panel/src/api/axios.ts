import axios from 'axios';

const envApiUrl = import.meta.env.VITE_API_BASE_URL;
const isLocalHost =
  typeof window !== 'undefined' &&
  (window.location.hostname === 'localhost' || window.location.hostname === '127.0.0.1');
const API_BASE_URL =
  envApiUrl && (!envApiUrl.includes('localhost') || isLocalHost)
    ? envApiUrl
    : isLocalHost
      ? 'http://localhost:3000/api/v1'
      : 'https://api.playxera.in/api/v1';

export const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

let refreshPromise: Promise<{ accessToken: string; refreshToken: string }> | null = null;

const refreshTokens = () => {
  if (!refreshPromise) {
    const refreshToken = localStorage.getItem('refreshToken');
    if (!refreshToken) {
      return Promise.reject(new Error('Refresh token is unavailable'));
    }

    refreshPromise = axios
      .post(`${API_BASE_URL}/auth/refresh`, { refreshToken })
      .then((res) => {
        const payload = res.data.data?.data || res.data.data || res.data;
        const accessToken = payload?.accessToken;
        const nextRefreshToken = payload?.refreshToken;
        if (typeof accessToken !== 'string' || !accessToken || typeof nextRefreshToken !== 'string' || !nextRefreshToken) {
          throw new Error('Refresh response did not contain both tokens');
        }

        localStorage.setItem('accessToken', accessToken);
        localStorage.setItem('refreshToken', nextRefreshToken);
        return { accessToken, refreshToken: nextRefreshToken };
      })
      .finally(() => {
        refreshPromise = null;
      });
  }

  return refreshPromise;
};

api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('accessToken');
    if (token && config.headers) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => Promise.reject(error),
);

api.interceptors.response.use(
  (response) => response,
  async (error) => {
    const originalRequest = error.config;
    const requestPath = originalRequest?.url?.split('?')[0].replace(/\/+$/, '');
    const isAuthRequest =
      requestPath === '/auth/login' ||
      requestPath === '/auth/register' ||
      requestPath === '/auth/refresh' ||
      requestPath === '/auth/send-otp' ||
      requestPath === '/auth/verify-otp';

    if (
      error.response?.status === 401 &&
      originalRequest &&
      !originalRequest._retry &&
      !isAuthRequest
    ) {
      originalRequest._retry = true;
      try {
        const tokens = await refreshTokens();
        originalRequest.headers = originalRequest.headers || {};
        originalRequest.headers.Authorization = `Bearer ${tokens.accessToken}`;
        return api(originalRequest);
      } catch (refreshErr) {
        localStorage.removeItem('accessToken');
        localStorage.removeItem('refreshToken');
        window.location.href = '/login?expired=1';
        return Promise.reject(refreshErr);
      }
    }

    return Promise.reject(error);
  },
);
