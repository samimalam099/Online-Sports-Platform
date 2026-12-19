import React from 'react';
import { useLocation, Link } from 'react-router-dom';
import { ChevronRight, Home } from 'lucide-react';

const SEGMENT_LABELS: Record<string, string> = {
  users: 'Users',
  wallets: 'Wallets & Finances',
  sports: 'Sports & Rules',
  matches: 'Matches',
  tournaments: 'Tournaments',
  achievements: 'Achievements',
  academies: 'Academies',
  coaches: 'Coaches',
  grounds: 'Grounds & Turfs',
  'discovered-places': 'Places Discovery',
  bookings: 'Bookings',
  marketplace: 'Marketplace',
  notifications: 'Notifications',
  reports: 'Reports & Analytics',
  audit: 'Audit Logs',
  settings: 'Settings',
};

const UUID_REGEX = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

function formatSegment(segment: string): string {
  if (SEGMENT_LABELS[segment]) return SEGMENT_LABELS[segment];
  if (UUID_REGEX.test(segment)) return `#${segment.slice(0, 8)}`;
  return segment
    .split('-')
    .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
    .join(' ');
}

export const Breadcrumbs: React.FC = () => {
  const location = useLocation();
  const pathnames = location.pathname.split('/').filter((x) => x);

  if (pathnames.length === 0) return null;

  return (
    <nav aria-label="Breadcrumb" className="flex items-center space-x-1.5 text-xs text-ink-muted mb-4">
      <Link to="/" className="hover:text-ink-primary transition-colors flex items-center gap-1">
        <Home className="w-3.5 h-3.5" />
        <span>Dashboard</span>
      </Link>
      {pathnames.map((name, index) => {
        const routeTo = `/${pathnames.slice(0, index + 1).join('/')}`;
        const isLast = index === pathnames.length - 1;
        const formattedName = formatSegment(name);

        return (
          <React.Fragment key={routeTo}>
            <ChevronRight className="w-3 h-3 opacity-60" />
            {isLast ? (
              <span className="font-medium text-ink-primary">{formattedName}</span>
            ) : (
              <Link to={routeTo} className="hover:text-ink-primary transition-colors">
                {formattedName}
              </Link>
            )}
          </React.Fragment>
        );
      })}
    </nav>
  );
};
