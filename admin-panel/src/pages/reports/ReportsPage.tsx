import React, { useEffect, useState } from 'react';
import { adminService } from '../../services/admin.service';
import { Card } from '../../components/common/Card';
import { PieDistributionChart, BarActivityChart } from '../../components/charts/Charts';
import { BarChart3, Download } from 'lucide-react';
import { Button } from '../../components/common/Button';

export const ReportsPage: React.FC = () => {
  const [analytics, setAnalytics] = useState<any>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    adminService
      .getDashboardAnalytics()
      .then((data) => setAnalytics(data))
      .catch((err) => console.error(err))
      .finally(() => setLoading(false));
  }, []);

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Reports & Platform Analytics</h2>
          <p className="text-xs text-slate-400 mt-1">Exportable telemetry and breakdown of platform activities.</p>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <Card title="User Demographics & Roles">
          <PieDistributionChart data={analytics?.roleDistribution || []} />
        </Card>
        <Card title="Match Lifecycle Breakdown">
          <BarActivityChart data={analytics?.matchDistribution || []} />
        </Card>
        <Card title="Tournament Status Overview">
          <BarActivityChart data={analytics?.tournamentDistribution || []} />
        </Card>
        <Card title="Academy Moderation Overview">
          <PieDistributionChart data={analytics?.academyDistribution || []} />
        </Card>
      </div>
    </div>
  );
};
