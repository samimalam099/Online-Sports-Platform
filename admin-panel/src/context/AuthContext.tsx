import React, { createContext, useContext, useState, useEffect } from 'react';
import { User } from '../types/user';
import { api } from '../services/api';

interface AuthContextType {
  user: User | null;
  token: string | null;
  isLoading: boolean;
  login: (identifier: string, password: string) => Promise<void>;
  register: (name: string, email: string, password: string) => Promise<void>;
  googleLogin: (googleData: { email?: string; name?: string; idToken?: string }) => Promise<void>;
  logout: () => void;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export const AuthProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [user, setUser] = useState<User | null>(null);
  const [token, setToken] = useState<string | null>(localStorage.getItem('accessToken'));
  const [isLoading, setIsLoading] = useState<boolean>(true);

  useEffect(() => {
    const initAuth = async () => {
      const storedToken = localStorage.getItem('accessToken');
      if (storedToken) {
        try {
          const res = await api.get('/auth/me');
          const fetchedUser = res.data.data?.data || res.data.data;
          
          if (!fetchedUser || fetchedUser.role !== 'ADMIN') {
            throw new Error('Access denied. Administrator privileges required.');
          }
          
          setUser(fetchedUser);
        } catch (err) {
          console.error('Failed to restore admin session:', err);
          localStorage.removeItem('accessToken');
          localStorage.removeItem('refreshToken');
          setUser(null);
          setToken(null);
        }
      }
      setIsLoading(false);
    };

    initAuth();
  }, []);

  const login = async (identifier: string, password: string) => {
    setIsLoading(true);
    try {
      const res = await api.post('/auth/login', { identifier, password });
      const payload = res.data.data?.data || res.data.data;
      const { user: loggedUser, accessToken, refreshToken } = payload || {};

      if (!loggedUser || loggedUser.role !== 'ADMIN') {
        throw new Error('Access Denied: Account does not have ADMIN privileges.');
      }

      localStorage.setItem('accessToken', accessToken);
      localStorage.setItem('refreshToken', refreshToken);
      setUser(loggedUser);
      setToken(accessToken);
    } finally {
      setIsLoading(false);
    }
  };

  const register = async (name: string, email: string, password: string) => {
    setIsLoading(true);
    try {
      const res = await api.post('/auth/admin-register', { name, email, password });
      const payload = res.data.data?.data || res.data.data;
      const { user: loggedUser, accessToken, refreshToken } = payload || {};

      if (!loggedUser) {
        throw new Error('Registration failed.');
      }

      localStorage.setItem('accessToken', accessToken);
      localStorage.setItem('refreshToken', refreshToken);
      setUser(loggedUser);
      setToken(accessToken);
    } finally {
      setIsLoading(false);
    }
  };

  const googleLogin = async (googleData: { email?: string; name?: string; idToken?: string }) => {
    setIsLoading(true);
    try {
      const res = await api.post('/auth/google', googleData);
      const payload = res.data.data?.data || res.data.data;
      const { user: loggedUser, accessToken, refreshToken } = payload || {};

      if (!loggedUser) {
        throw new Error('Google authentication failed.');
      }

      localStorage.setItem('accessToken', accessToken);
      localStorage.setItem('refreshToken', refreshToken);
      setUser(loggedUser);
      setToken(accessToken);
    } finally {
      setIsLoading(false);
    }
  };

  const logout = async () => {
    const refreshToken = localStorage.getItem('refreshToken');
    try {
      if (refreshToken) {
        await api.post('/auth/logout', { refreshToken });
      }
    } catch (err) {
      console.warn('Logout request failed:', err);
    } finally {
      localStorage.removeItem('accessToken');
      localStorage.removeItem('refreshToken');
      setUser(null);
      setToken(null);
    }
  };

  return (
    <AuthContext.Provider value={{ user, token, isLoading, login, register, googleLogin, logout }}>
      {children}
    </AuthContext.Provider>
  );
};

export const useAuth = () => {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
};
