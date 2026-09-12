import React, { useEffect, useState } from 'react';
import { tournamentsService } from '../../services/tournaments.service';
import { Tournament } from '../../types/tournament';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { TableSkeleton } from '../../components/common/Skeleton';
import { EmptyState } from '../../components/common/EmptyState';
import { Award, Calendar, Users } from 'lucide-react';

export const TournamentsListPage: React.FC = () => {
  const [tournaments, setTournaments] = useState<Tournament[]>([]);
  const [meta, setMeta] = useState({ page: 1, limit: 10, total: 0, totalPages: 1 });
  const [loading, setLoading] = useState(true);

  const fetchTournaments = async () => {
    setLoading(true);
    try {
      const res = await tournamentsService.getTournaments({
        page: meta.page,
        limit: meta.limit,
      });
      setTournaments(Array.isArray(res.data) ? res.data : []);
      setMeta(res.meta || { page: 1, limit: 20, total: 0, totalPages: 1 });
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchTournaments();
  }, [meta.page]);

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Tournament Management</h2>
          <p className="text-xs text-slate-400 mt-1">Audit tournament brackets, formats, and standings.</p>
        </div>
      </div>

      <Card title={`All Tournaments (${meta.total})`}>
        {loading ? (
          <TableSkeleton />
        ) : tournaments.length === 0 ? (
          <EmptyState title="No tournaments found" description="No tournaments created on the platform yet." />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs text-slate-300">
              <thead className="bg-slate-950/60 text-slate-400 uppercase tracking-wider text-[10px]">
                <tr>
                  <th className="py-3 px-4">Tournament Name</th>
                  <th className="py-3 px-4">Sport</th>
                  <th className="py-3 px-4">Format</th>
                  <th className="py-3 px-4">Max Teams</th>
                  <th className="py-3 px-4">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60">
                {tournaments.map((t) => (
                  <tr key={t.id} className="hover:bg-slate-800/40">
                    <td className="py-3 px-4 font-semibold text-slate-100">{t.name}</td>
                    <td className="py-3 px-4 text-slate-400">{t.sport?.name || 'General'}</td>
                    <td className="py-3 px-4">
                      <Badge variant="info">{t.format}</Badge>
                    </td>
                    <td className="py-3 px-4 text-slate-400">{t.maxTeams} Teams</td>
                    <td className="py-3 px-4">
                      <Badge variant={t.status === 'ONGOING' ? 'danger' : t.status === 'COMPLETED' ? 'success' : 'neutral'}>
                        {t.status}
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
