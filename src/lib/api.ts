/**
 * API client for backend communication
 */

import axios from 'axios';

// Types
export interface ApiResponse<T = any> {
  data: T;
  message?: string;
  success: boolean;
}

export interface User {
  id: number;
  email: string;
  username: string;
  full_name?: string;
  bio?: string;
  avatar_url?: string;
  is_active: boolean;
  is_superuser: boolean;
  created_at: string;
  updated_at?: string;
  last_login?: string;
}

export interface Post {
  id: number;
  title: string;
  slug: string;
  content: string;
  excerpt?: string;
  featured_image?: string;
  is_published: boolean;
  is_featured: boolean;
  meta_title?: string;
  meta_description?: string;
  author_id: number;
  created_at: string;
  updated_at?: string;
  published_at?: string;
}

export interface LoginCredentials {
  username: string;
  password: string;
}

export interface RegisterData {
  email: string;
  username: string;
  password: string;
  full_name?: string;
}

export interface AuthToken {
  access_token: string;
  token_type: string;
}

// API Configuration
const API_BASE_URL =
  process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000/api/v1';

class ApiClient {
  private client: any;
  private token: string | null = null;

  constructor() {
    this.client = axios.create({
      baseURL: API_BASE_URL,
      timeout: 10000,
      headers: {
        'Content-Type': 'application/json',
      },
    });

    // Request interceptor to add auth token
    this.client.interceptors.request.use(
      (config: any) => {
        if (this.token) {
          config.headers.Authorization = `Bearer ${this.token}`;
        }
        return config;
      },
      (error: any) => Promise.reject(error)
    );

    // Response interceptor for error handling
    this.client.interceptors.response.use(
      (response: any) => response,
      (error: any) => {
        if (error.response?.status === 401) {
          this.clearToken();
          // Redirect to login if needed
          if (typeof window !== 'undefined') {
            window.location.href = '/login';
          }
        }
        return Promise.reject(error);
      }
    );

    // Load token from localStorage on client side
    if (typeof window !== 'undefined') {
      const savedToken = localStorage.getItem('access_token');
      if (savedToken) {
        this.token = savedToken;
      }
    }
  }

  // Token management
  setToken(token: string) {
    this.token = token;
    if (typeof window !== 'undefined') {
      localStorage.setItem('access_token', token);
    }
  }

  clearToken() {
    this.token = null;
    if (typeof window !== 'undefined') {
      localStorage.removeItem('access_token');
    }
  }

  getToken(): string | null {
    return this.token;
  }

  isAuthenticated(): boolean {
    return !!this.token;
  }

  // Generic request methods
  private async request<T>(config: any): Promise<T> {
    try {
      const response = await this.client.request(config);
      return response.data;
    } catch (error: any) {
      throw new Error(
        error.response?.data?.detail ||
          error.response?.data?.message ||
          error.message ||
          'An error occurred'
      );
    }
  }

  async get<T>(url: string, config?: any): Promise<T> {
    return this.request<T>({ ...config, method: 'GET', url });
  }

  async post<T>(url: string, data?: any, config?: any): Promise<T> {
    return this.request<T>({ ...config, method: 'POST', url, data });
  }

  async put<T>(url: string, data?: any, config?: any): Promise<T> {
    return this.request<T>({ ...config, method: 'PUT', url, data });
  }

  async delete<T>(url: string, config?: any): Promise<T> {
    return this.request<T>({ ...config, method: 'DELETE', url });
  }

  // Authentication endpoints
  async login(credentials: LoginCredentials): Promise<AuthToken> {
    const formData = new FormData();
    formData.append('username', credentials.username);
    formData.append('password', credentials.password);

    const token = await this.post<AuthToken>('/auth/login', formData, {
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
      },
    });

    this.setToken(token.access_token);
    return token;
  }

  async register(userData: RegisterData): Promise<User> {
    return this.post<User>('/auth/register', userData);
  }

  async logout(): Promise<void> {
    this.clearToken();
  }

  // User endpoints
  async getCurrentUser(): Promise<User> {
    return this.get<User>('/users/me');
  }

  async updateCurrentUser(userData: Partial<User>): Promise<User> {
    return this.put<User>('/users/me', userData);
  }

  async getUsers(skip = 0, limit = 100): Promise<User[]> {
    return this.get<User[]>(`/users?skip=${skip}&limit=${limit}`);
  }

  async getUser(userId: number): Promise<User> {
    return this.get<User>(`/users/${userId}`);
  }

  // Post endpoints
  async getPosts(
    skip = 0,
    limit = 10,
    publishedOnly = true
  ): Promise<{
    posts: Post[];
    total: number;
    page: number;
    per_page: number;
    pages: number;
  }> {
    return this.get<any>(
      `/posts?skip=${skip}&limit=${limit}&published_only=${publishedOnly}`
    );
  }

  async getPost(postId: number): Promise<Post> {
    return this.get<Post>(`/posts/${postId}`);
  }

  async getPostBySlug(slug: string): Promise<Post> {
    return this.get<Post>(`/posts/slug/${slug}`);
  }

  async createPost(postData: Partial<Post>): Promise<Post> {
    return this.post<Post>('/posts', postData);
  }

  async updatePost(postId: number, postData: Partial<Post>): Promise<Post> {
    return this.put<Post>(`/posts/${postId}`, postData);
  }

  async deletePost(postId: number): Promise<void> {
    return this.delete(`/posts/${postId}`);
  }

  async getMyPosts(skip = 0, limit = 10): Promise<Post[]> {
    return this.get<Post[]>(`/posts/my-posts?skip=${skip}&limit=${limit}`);
  }

  // Health check
  async healthCheck(): Promise<{
    status: string;
    service: string;
    version: string;
  }> {
    return this.get('/health');
  }
}

// Create and export singleton instance
export const apiClient = new ApiClient();

// Export default
export default apiClient;
