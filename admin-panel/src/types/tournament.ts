export type TournamentStatus =
  | 'DRAFT'
  | 'REGISTRATION_OPEN'
  | 'REGISTRATION_CLOSED'
  | 'FIXTURES_GENERATED'
  | 'ONGOING'
  | 'COMPLETED'
  | 'CANCELLED';

export type TournamentFormat =
  | 'LEAGUE'
  | 'ROUND_ROBIN'
  | 'GROUP_STAGE'
  | 'KNOCKOUT'
  | 'GROUP_AND_KNOCKOUT';

export interface Tournament {
  id: string;
  name: string;
  slug: string;
  description: string | null;
  sportId: string;
  organizerId: string;
  location: string | null;
  city: string | null;
  state: string | null;
  startDate: string;
  endDate: string;
  maxTeams: number;
  entryFee: number;
  format: TournamentFormat;
  status: TournamentStatus;
  createdAt: string;
  sport?: any;
  organizer?: any;
  registrations?: any[];
  groups?: any[];
  matches?: any[];
}
