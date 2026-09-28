import React, { useEffect, useState } from 'react';
import { matchesService } from '../../services/matches.service';
import { Match } from '../../types/match';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { TableSkeleton } from '../../components/common/Skeleton';
import { EmptyState } from '../../components/common/EmptyState';
import { Calendar, MapPin, Trash2, CheckCircle2 } from 'lucide-react';

export const MatchesListPage: React.FC = () => {
  const [matches, setMatches] = useState<Match[]>([]);
  const [meta, setMeta] = useState({ page: 1, limit: 10, total: 0, totalPages: 1 });
  const [statusFilter, setStatusFilter] = useState('');
  const [loading, setLoading] = useState(true);
  const [updatingId, setUpdatingId] = useState<string | null>(null);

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

  const handleStatusChange = async (matchId: string, newStatus: string) => {
    setUpdatingId(matchId);
    try {
      await matchesService.updateMatchStatus(matchId, newStatus);
      await fetchMatches();
    } catch (err) {
      console.error('Failed to update match status:', err);
      alert('Failed to update status. Please try again.');
    } finally {
      setUpdatingId(null);
    }
  };

  const handleDeleteMatch = async (matchId: string, title: string) => {
    if (!window.confirm(`Are you sure you want to delete match "${title}"? This action cannot be undone.`)) {
      return;
    }
    setUpdatingId(matchId);
    try {
      await matchesService.deleteMatch(matchId);
      await fetchMatches();
    } catch (err) {
      console.error('Failed to delete match:', err);
      alert('Failed to delete match. Please try again.');
    } finally {
      setUpdatingId(null);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Match Management</h2>
          <p className="text-xs text-slate-400 mt-1">Audit platform matches, schedules, update status, and manage records.</p>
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
                  <th className="py-3 px-4 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60">
                {matches.map((m) => {
                  const isPast = new Date(m.scheduledAt) < new Date();
                  const effectiveStatus = (m.status === 'UPCOMING' || m.status === 'REGISTRATION_OPEN') && isPast ? 'COMPLETED' : m.status;

                  return (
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
                        <Badge variant={effectiveStatus === 'LIVE' ? 'danger' : effectiveStatus === 'COMPLETED' ? 'success' : 'neutral'}>
                          {effectiveStatus}
                        </Badge>
                      </td>
                      <td className="py-3 px-4 text-right">
                        <div className="flex items-center justify-end gap-2">
                          {effectiveStatus !== 'COMPLETED' && (
                            <button
                              onClick={() => handleStatusChange(m.id, 'COMPLETED')}
                              disabled={updatingId === m.id}
                              title="Mark as Completed"
                              className="px-2 py-1 bg-emerald-500/10 hover:bg-emerald-500/20 text-emerald-400 border border-emerald-500/30 rounded flex items-center gap-1 text-[11px] font-medium transition-colors"
                            >
                              <CheckCircle2 className="w-3.5 h-3.5" />
                              <span>Complete</span>
                            </button>
                          )}
                          <select
                            value={effectiveStatus}
                            disabled={updatingId === m.id}
                            onChange={(e) => handleStatusChange(m.id, e.target.value)}
                            className="bg-slate-950 border border-slate-800 rounded px-2 py-1 text-[11px] text-slate-300 focus:outline-none focus:border-slate-600"
                          >
                            <option value="REGISTRATION_OPEN">Open</option>
                            <option value="UPCOMING">Upcoming</option>
                            <option value="LIVE">Live</option>
                            <option value="COMPLETED">Completed</option>
                            <option value="CANCELLED">Cancelled</option>
                          </select>
                          <button
                            onClick={() => handleDeleteMatch(m.id, m.title)}
                            disabled={updatingId === m.id}
                            title="Delete Match"
                            className="p-1 text-slate-400 hover:text-red-400 hover:bg-red-500/10 rounded transition-colors"
                          >
                            <Trash2 className="w-4 h-4" />
                          </button>
                        </div>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </Card>
    </div>
  );
};
