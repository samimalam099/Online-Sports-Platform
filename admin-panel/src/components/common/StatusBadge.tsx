import React from 'react';
import { Badge, BadgeVariant } from './Badge';

const STATUS_VARIANT_MAP: Record<string, BadgeVariant> = {
  ACTIVE: 'success',
  APPROVED: 'success',
  VERIFIED: 'success',
  CONFIRMED: 'success',
  COMPLETED: 'success',
  PAID: 'success',
  DELIVERED: 'success',
  CREDIT: 'success',
  SUCCESS: 'success',

  PENDING: 'warning',
  PROCESSING: 'warning',
  PACKED: 'warning',
  UPCOMING: 'warning',
  REGISTRATION_OPEN: 'warning',

  LIVE: 'info',
  SHIPPED: 'info',
  OUT_FOR_DELIVERY: 'info',
  COACH: 'info',
  ORGANIZER: 'info',
  GROUND_OWNER: 'info',

  REJECTED: 'danger',
  CANCELLED: 'danger',
  SUSPENDED: 'danger',
  FAILED: 'danger',
  INACTIVE: 'danger',
  DEBIT: 'danger',
  ADMIN: 'danger',
};

interface StatusBadgeProps {
  status?: string | null;
  label?: string;
  className?: string;
}

export const StatusBadge: React.FC<StatusBadgeProps> = ({
  status,
  label,
  className = '',
}) => {
  const normalized = (status || 'UNKNOWN').toUpperCase();
  const variant: BadgeVariant = STATUS_VARIANT_MAP[normalized] || 'neutral';
  const display = label || normalized.replace(/_/g, ' ');

  return (
    <Badge variant={variant} className={className}>
      {display}
    </Badge>
  );
};
