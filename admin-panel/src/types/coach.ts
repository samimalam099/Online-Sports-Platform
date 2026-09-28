export interface Coach {
  id: string;
  userId: string;
  sportId?: string | null;
  specialization: string;
  experienceYears: number;
  qualification: string | null;
  city: string | null;
  state: string | null;
  country: string | null;
  locationAddress?: string | null;
  bio: string | null;
  phone: string | null;
  email: string | null;
  mode?: string;
  onlineEnabled?: boolean;
  offlineEnabled?: boolean;
  hourlyRate?: number;
  certifications?: any;
  isAvailable: boolean;
  verificationStatus: 'PENDING' | 'VERIFIED' | 'REJECTED';
  createdAt: string;
  user?: any;
  sport?: any;
  academies?: any[];
  sessions?: any[];
  availabilitySlots?: any[];
}
