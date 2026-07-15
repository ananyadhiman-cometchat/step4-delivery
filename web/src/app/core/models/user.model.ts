export type UserRole = 'admin' | 'dispatcher' | 'courier' | 'customer' | 'smoke';
export type UserStatus = 'active' | 'inactive' | 'suspended';

export interface User {
  uid: string;
  name: string;
  email: string;
  role: UserRole;
  avatar_url: string | null;
  phone?: string | null;
  status: UserStatus;
  created_at: string;
}

export interface AuthUser {
  uid: string;
  name: string;
  role: UserRole;
  avatar_url: string | null;
}

export interface AuthResponse {
  token: string;
  cometchat_auth_token: string;
  user: AuthUser;
}
