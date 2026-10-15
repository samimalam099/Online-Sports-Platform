export type VerificationStatus = 'PENDING' | 'VERIFIED' | 'REJECTED';

export interface Academy {
  id: string;
  ownerId: string;
  academyName: string;
  slug: string;
  description: string | null;
  address: string | null;
  city: string | null;
  state: string | null;
  country: string | null;
  phone: string | null;
  email: string | null;
  verificationStatus: VerificationStatus;
  isActive: boolean;
  requiresApproval: boolean;
  latitude: number | null;
  longitude: number | null;
  createdAt: string;
  updatedAt: string;
  owner?: any;
  academySports?: any[];
  coaches?: any[];
  sessions?: any[];
  memberships?: any[];
}
