import React from 'react';
import { Card } from '../../components/common/Card';
import { EmptyState } from '../../components/common/EmptyState';
import { Badge } from '../../components/common/Badge';
import { ShoppingBag } from 'lucide-react';

export const MarketplacePage: React.FC = () => {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Marketplace Management</h2>
          <p className="text-xs text-slate-400 mt-1">Sports equipment, products, and order moderation.</p>
        </div>
        <Badge variant="neutral">Marketplace Module Pending</Badge>
      </div>

      <Card>
        <EmptyState
          icon={<ShoppingBag className="w-10 h-10 text-blue-400" />}
          title="Marketplace API Status"
          description="E-commerce products & order processing APIs are not yet implemented on the backend. UI structure is prepared for future integration."
        />
      </Card>
    </div>
  );
};
