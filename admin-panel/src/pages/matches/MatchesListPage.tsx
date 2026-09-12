import React, { useEffect, useState } from 'react';
import { matchesService } from '../../services/matches.service';
import { Match } from '../../types/match';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { TableSkeleton } from '../../components/common/Skeleton';
import { EmptyState } from '../../components/common/EmptyState';
import { Swords, Calendar, MapPin } from 'lucide-react';

export const MatchesListPage: React.FC = () => {
  const [matches, setMatches] = useState<Match[]>([]);
  const [meta, setMeta] = useState({ page: 1, limit: 10, total: 0, totalPages: 1 });
  const [statusFilter, setStatusFilter] = useState('');
  const [loading, setLoading] = useState(true);

  const fetchMatches = async () => {
    setLoading(true);
    try {
      const res = await matchesService.getMatches({
        status: statusFilter || undefined,
        page: meta.page,
        limit: meta.limit,
      });
      setMatches(Array.isArray(res.data) ? res.data : []);
      setMeta(res.meta || { page: 1, limit: 20, total: 0, totalPages: 1 });
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchMatches();
  }, [meta.page, statusFilter]);

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Match Management</h2>
          <p className="text-xs text-slate-400 mt-1">Audit platform matches, schedules, and registered teams.</p>
        </div>
        <select
          value={statusFilter}
          onChange={(e) => setStatusFilter(e.target.value)}
          className="bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
        >
          <option value="">All Match Statuses</option>
          <option value="REGISTRATION_OPEN">Registration Open</option>
          <option value="UPCOMING">Upcoming</option>
          <option value="LIVE">Live</option>
          <option value="COMPLETED">Completed</option>
          <option value="CANCELLED">Cancelled</option>
        </select>
      </div>

      <Card title={`Platform Matches (${meta.total})`}>
        {loading ? (
          <TableSkeleton />
        ) : matches.length === 0 ? (
          <EmptyState title="No matches found" description="Try selecting a different status filter." />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs text-slate-300">
              <thead className="bg-slate-950/60 text-slate-400 uppercase tracking-wider text-[10px]">
                <tr>
                  <th className="py-3 px-4">Match Title</th>
                  <th className="py-3 px-4">Sport</th>
                  <th className="py-3 px-4">Schedule</th>
                  <th className="py-3 px-4">Venue</th>
                  <th className="py-3 px-4">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60">
                {matches.map((m) => (
                  <tr key={m.id} className="hover:bg-slate-800/40">
                    <td className="py-3 px-4 font-semibold text-slate-100">{m.title}</td>
                    <td className="py-3 px-4 text-slate-400">{m.sport?.name || 'General'}</td>
                    <td className="py-3 px-4 text-slate-400">
                      <div className="flex items-center gap-1">
                        <Calendar className="w-3.5 h-3.5 text-slate-500 shrink-0" />
                        <span>{new Date(m.scheduledAt).toLocaleDateString()}</span>
                      </div>
                    </td>
                    <td className="py-3 px-4 text-slate-400">
                      <div className="flex items-center gap-1">
                        <MapPin className="w-3.5 h-3.5 text-slate-500 shrink-0" />
                        <span>{m.venue || m.city || 'TBD'}</span>
                      </div>
                    </td>
                    <td className="py-3 px-4">
                      <Badge variant={m.status === 'LIVE' ? 'danger' : m.status === 'COMPLETED' ? 'success' : 'neutral'}>
                        {m.status}
                      </Badge>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>
    </div>
  );
};
