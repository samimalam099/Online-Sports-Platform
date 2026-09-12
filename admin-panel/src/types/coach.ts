export interface Coach {
  id: string;
  userId: string;
  specialization: string;
  experienceYears: number;
  qualification: string | null;
  city: string | null;
  state: string | null;
  country: string | null;
  bio: string | null;
  phone: string | null;
  email: string | null;
  isAvailable: boolean;
  verificationStatus: 'PENDING' | 'VERIFIED' | 'REJECTED';
  createdAt: string;
  user?: any;
  academies?: any[];
  sessions?: any[];
  availabilitySlots?: any[];
}
