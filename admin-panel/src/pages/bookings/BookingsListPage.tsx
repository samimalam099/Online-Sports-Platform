import React from 'react';
import { Card } from '../../components/common/Card';
import { EmptyState } from '../../components/common/EmptyState';
import { Badge } from '../../components/common/Badge';
import { CalendarCheck, AlertCircle } from 'lucide-react';

export const BookingsListPage: React.FC = () => {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Booking Management</h2>
          <p className="text-xs text-slate-400 mt-1">Ground & Academy session bookings administration.</p>
        </div>
        <Badge variant="warning">Ground Booking API Pending (Phase 7 Scope)</Badge>
      </div>

      <Card>
        <EmptyState
          icon={<CalendarCheck className="w-10 h-10 text-amber-400" />}
          title="Booking Module Infrastructure Status"
          description="Academy Session & Membership bookings are active in Phase 6. Dedicated Ground Booking API integration is scheduled for Phase 7 backend expansion."
        />
      </Card>
    </div>
  );
};
