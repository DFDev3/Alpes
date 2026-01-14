/**
 * API Service for Authentication
 */
import axios from 'axios';

const API_BASE_URL = process.env.REACT_APP_API_BASE_URL || 'http://127.0.0.1:8000/api/v1';

export interface LoginCredentials {
  email: string;
  password: string;
}

export interface LoginResponse {
  user_id: string;
  nombre: string;
  email: string;
  role: 'SUPER_ADMIN' | 'ADMIN_MUNICIPIO' | 'TURISTA';
  token: string;
  refresh_token: string;
}

export interface User {
  user_id: string;
  nombre: string;
  email: string;
  role: 'SUPER_ADMIN' | 'ADMIN_MUNICIPIO' | 'TURISTA';
}

/**
 * Login user and get JWT tokens
 */
export const login = async (credentials: LoginCredentials): Promise<LoginResponse> => {
  const response = await axios.post(`${API_BASE_URL}/auth/login/`, credentials);
  return response.data;
};

/**
 * Refresh access token using refresh token
 */
export const refreshToken = async (refreshToken: string): Promise<{ token: string; refresh_token: string }> => {
  const response = await axios.post(`${API_BASE_URL}/auth/refresh/`, {
    refresh_token: refreshToken,
  });
  return response.data;
};

/**
 * Store auth tokens in localStorage
 */
export const storeTokens = (token: string, refreshToken: string): void => {
  localStorage.setItem('access_token', token);
  localStorage.setItem('refresh_token', refreshToken);
};

/**
 * Store user data in localStorage
 */
export const storeUser = (user: User): void => {
  localStorage.setItem('user', JSON.stringify(user));
};

/**
 * Get stored access token
 */
export const getAccessToken = (): string | null => {
  return localStorage.getItem('access_token');
};

/**
 * Get stored refresh token
 */
export const getRefreshToken = (): string | null => {
  return localStorage.getItem('refresh_token');
};

/**
 * Get stored user data
 */
export const getStoredUser = (): User | null => {
  const userStr = localStorage.getItem('user');
  if (!userStr) return null;
  try {
    return JSON.parse(userStr);
  } catch {
    return null;
  }
};

/**
 * Clear all auth data (logout)
 */
export const clearAuth = (): void => {
  localStorage.removeItem('access_token');
  localStorage.removeItem('refresh_token');
  localStorage.removeItem('user');
};

/**
 * Check if user is authenticated
 */
export const isAuthenticated = (): boolean => {
  return !!getAccessToken();
};

/**
 * Check if user is super admin
 */
export const isSuperAdmin = (): boolean => {
  const user = getStoredUser();
  return user?.role === 'SUPER_ADMIN';
};

/**
 * Check if user is admin (municipio or super)
 */
export const isAdmin = (): boolean => {
  const user = getStoredUser();
  return user?.role === 'SUPER_ADMIN' || user?.role === 'ADMIN_MUNICIPIO';
};
