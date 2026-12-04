export type Role = 'PLAYER' | 'ORGANIZER' | 'COACH' | 'GROUND_OWNER' | 'ADMIN';

export interface User {
  id: string;
  name: string;
  email: string;
  mobile: string | null;
  role: Role;
  isActive: boolean;
  isVerified: boolean;
  createdAt: string;
  updatedAt: string;
  state?: string;
  district?: string;
  country?: string;
  address?: string;
  playerProfile?: any;
  organizerProfile?: any;
  coachProfile?: any;
  teams?: any[];
  tournaments?: any[];
  organizedMatches?: any[];
  bookings?: any[];
}

export interface UserStats {
  totalUsers: number;
  activeUsers: number;
  newUsersToday: number;
  newUsersThisMonth: number;
  totalPlayers: number;
  totalOrganizers: number;
  totalCoaches: number;
  pendingAccounts: number;
}

export interface UserQueryParams {
  search?: string;
  role?: Role | '';
  isActive?: boolean;
  state?: string;
  district?: string;
  sortBy?: 'newest' | 'oldest' | 'name-asc' | 'name-desc' | 'role';
  page?: number;
  limit?: number;
}
