import React, { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { adminService } from '../../services/admin.service';
import { MetricCard } from '../../components/charts/MetricCard';
import { PieDistributionChart, BarActivityChart } from '../../components/charts/Charts';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Skeleton } from '../../components/common/Skeleton';
import { Users, Building2, UserCheck, Trophy, Swords, Award, AlertCircle, RefreshCw } from 'lucide-react';

export const DashboardPage: React.FC = () => {
  const navigate = useNavigate();
  const [stats, setStats] = useState<any>(null);
  const [analytics, setAnalytics] = useState<any>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const fetchDashboardData = async () => {
    setLoading(true);
    setError(null);
    try {
      const [statsData, analyticsData] = await Promise.all([
        adminService.getDashboardStats(),
        adminService.getDashboardAnalytics(),
      ]);
      setStats(statsData);
      setAnalytics(analyticsData);
    } catch (err: any) {
      console.error('Failed to load admin dashboard:', err);
      setError('Failed to connect to NestJS backend APIs. Please verify MySQL database & backend status.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchDashboardData();
  }, []);

  if (loading) {
    return (
      <div className="space-y-6">
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          {Array.from({ length: 8 }).map((_, i) => (
            <div key={i} className="bg-slate-900 border border-slate-800 p-5 rounded-xl space-y-2">
              <Skeleton className="h-4 w-24" />
              <Skeleton className="h-8 w-16" />
            </div>
          ))}
        </div>
      </div>
    );
  }

  if (error) {
    return (
      <div className="p-6 bg-rose-500/10 border border-rose-500/20 rounded-xl flex items-center justify-between text-rose-400 text-sm">
        <div className="flex items-center gap-3">
          <AlertCircle className="w-5 h-5 shrink-0" />
          <span>{error}</span>
        </div>
        <button
          onClick={fetchDashboardData}
          className="flex items-center gap-2 px-3 py-1.5 bg-rose-500/20 hover:bg-rose-500/30 rounded-lg text-xs font-medium transition-colors"
        >
          <RefreshCw className="w-3.5 h-3.5" /> Retry
        </button>
      </div>
    );
  }

  const overview = stats?.overview || {};

  return (
    <div className="space-y-8">
      {/* Top Banner */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 bg-gradient-to-r from-blue-900/30 to-slate-900 border border-slate-800 p-6 rounded-2xl">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Playxera Platform Executive Overview</h2>
          <p className="text-xs text-slate-400 mt-1">Real-time system telemetry and platform activity metrics.</p>
        </div>
        <button
          onClick={fetchDashboardData}
          className="px-3.5 py-2 bg-slate-800 hover:bg-slate-700 text-slate-200 border border-slate-700 rounded-xl text-xs font-medium flex items-center gap-2 transition-colors"
        >
          <RefreshCw className="w-3.5 h-3.5 text-blue-400" /> Refresh Data
        </button>
      </div>

      {/* Metric Cards Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <MetricCard
          title="Total Users"
          value={overview.totalUsers || 0}
          subtitle={`${overview.activeUsers || 0} active accounts`}
          icon={<Users className="w-5 h-5" />}
          onClick={() => navigate('/users')}
        />
        <MetricCard
          title="Total Players"
          value={overview.totalPlayers || 0}
          subtitle="Registered athletes"
          icon={<Users className="w-5 h-5" />}
          onClick={() => navigate('/users?role=PLAYER')}
        />
        <MetricCard
          title="Academies"
          value={overview.totalAcademies || 0}
          subtitle={`${overview.pendingVerificationRequests || 0} pending verification`}
          icon={<Building2 className="w-5 h-5" />}
          onClick={() => navigate('/academies')}
        />
        <MetricCard
          title="Certified Coaches"
          value={overview.totalCoaches || 0}
          subtitle="Registered coaches"
          icon={<UserCheck className="w-5 h-5" />}
          onClick={() => navigate('/coaches')}
        />
        <MetricCard
          title="Catalog Sports"
          value={overview.totalSports || 0}
          subtitle="Active platform sports"
          icon={<Trophy className="w-5 h-5" />}
          onClick={() => navigate('/sports')}
        />
        <MetricCard
          title="Total Matches"
          value={overview.totalMatches || 0}
          subtitle="Organized matches"
          icon={<Swords className="w-5 h-5" />}
          onClick={() => navigate('/matches')}
        />
        <MetricCard
          title="Tournaments"
          value={overview.totalTournaments || 0}
          subtitle="Created tournaments"
          icon={<Award className="w-5 h-5" />}
          onClick={() => navigate('/tournaments')}
        />
        <MetricCard
          title="Pending Moderation"
          value={overview.pendingVerificationRequests || 0}
          subtitle="Requires admin review"
          icon={<AlertCircle className="w-5 h-5" />}
          onClick={() => navigate('/academies?verified=false')}
        />
      </div>

      {/* Analytics Charts */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <Card title="User Role Composition" subtitle="Distribution of user roles across Playxera">
          <PieDistributionChart data={analytics?.roleDistribution || []} />
        </Card>
        <Card title="Match Lifecycle Status" subtitle="Matches grouped by operational status">
          <BarActivityChart data={analytics?.matchDistribution || []} />
        </Card>
      </div>

      {/* Recent Registrations Table */}
      <Card title="Recent Registrations" subtitle="Latest 5 user signups on Playxera">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-xs text-slate-300">
            <thead className="bg-slate-950/60 text-slate-400 uppercase tracking-wider text-[10px]">
              <tr>
                <th className="py-3 px-4">User</th>
                <th className="py-3 px-4">Contact</th>
                <th className="py-3 px-4">Role</th>
                <th className="py-3 px-4">Registered Date</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-800/60">
              {stats?.recentUsers?.map((u: any) => (
                <tr key={u.id} className="hover:bg-slate-800/40">
                  <td className="py-3 px-4 font-semibold text-slate-100">{u.name}</td>
                  <td className="py-3 px-4 text-slate-400">{u.email}</td>
                  <td className="py-3 px-4">
                    <Badge variant={u.role === 'ADMIN' ? 'danger' : u.role === 'COACH' ? 'info' : 'neutral'}>
                      {u.role}
                    </Badge>
                  </td>
                  <td className="py-3 px-4 text-slate-400">
                    {new Date(u.createdAt).toLocaleDateString()}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </Card>
    </div>
  );
};
