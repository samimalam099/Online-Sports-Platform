export type MatchStatus =
  | 'DRAFT'
  | 'REGISTRATION_OPEN'
  | 'REGISTRATION_CLOSED'
  | 'UPCOMING'
  | 'LIVE'
  | 'COMPLETED'
  | 'CANCELLED';

export interface Match {
  id: string;
  sportId: string;
  organizerId: string;
  title: string;
  description: string | null;
  matchType: string;
  venue: string | null;
  city: string | null;
  state: string | null;
  country: string | null;
  scheduledAt: string;
  registrationStart: string | null;
  registrationEnd: string | null;
  maxPlayers: number;
  status: MatchStatus;
  createdAt: string;
  updatedAt: string;
  sport?: any;
  organizer?: any;
  matchTeams?: any[];
  matchPlayers?: any[];
  registrations?: any[];
}
