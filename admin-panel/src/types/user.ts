export type Role = 'PLAYER' | 'ORGANIZER' | 'COACH' | 'ADMIN';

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
  playerProfile?: any;
  organizerProfile?: any;
  coachProfile?: any;
}
