export interface Sport {
  id: string;
  name: string;
  slug: string;
  description: string | null;
  icon: string | null;
  isActive: boolean;
  isTeamSport: boolean;
  minPlayers: number;
  maxPlayers: number;
  substitutes: number;
  scoringType: string;
  matchFormat: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface GameRule {
  id: string;
  sportId: string;
  title: string;
  description: string;
  ruleType: string;
  createdAt: string;
}
