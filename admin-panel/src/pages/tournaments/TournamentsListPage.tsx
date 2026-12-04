import React, { useEffect, useState } from 'react';
import { tournamentsService } from '../../services/tournaments.service';
import { Tournament } from '../../types/tournament';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { TableSkeleton } from '../../components/common/Skeleton';
import { EmptyState } from '../../components/common/EmptyState';
import { Modal } from '../../components/common/Modal';
import { Award, Calendar, Users, Eye, ChevronRight, Plus, Trash2 } from 'lucide-react';
import { TournamentDetailModal } from './TournamentDetailModal';
import { sportsApi } from '../../api/sports.api';
import { Sport } from '../../types/sport';

export const TournamentsListPage: React.FC = () => {
  const [tournaments, setTournaments] = useState<Tournament[]>([]);
  const [meta, setMeta] = useState({ page: 1, limit: 10, total: 0, totalPages: 1 });
  const [loading, setLoading] = useState(true);
  const [selectedTournament, setSelectedTournament] = useState<Tournament | null>(null);
  const [isModalOpen, setIsModalOpen] = useState(false);

  // Add Modal State
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [newTournament, setNewTournament] = useState({
    name: '',
    location: '',
    city: '',
    startDate: '',
    endDate: '',
    entryFee: 0,
    sportId: '',
  });
  const [sports, setSports] = useState<Sport[]>([]);
  const [submittingTournament, setSubmittingTournament] = useState(false);
  const [deletingId, setDeletingId] = useState<string | null>(null);

  const handleDeleteTournament = async (t: Tournament) => {
    if (!window.confirm(`Are you sure you want to permanently delete tournament "${t.name}"? This action cannot be undone.`)) {
      return;
    }
    setDeletingId(t.id);
    try {
      await tournamentsService.deleteTournament(t.id);
      setTournaments((prev) => prev.filter((item) => item.id !== t.id));
      setMeta((prev) => ({ ...prev, total: Math.max(0, prev.total - 1) }));
    } catch (err: any) {
      console.error(err);
      alert('Failed to delete tournament: ' + (err.response?.data?.message || err.message || err));
    } finally {
      setDeletingId(null);
    }
  };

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

  useEffect(() => {
    sportsApi.getSports()
      .then((items: Sport[]) => {
        setSports(items);
        setNewTournament((current) => ({
          ...current,
          sportId: current.sportId || items[0]?.id || '',
        }));
      })
      .catch((err) => {
        console.error('Failed to load sports:', err);
        window.alert('Could not load sports. Please retry before creating a tournament.');
      });
  }, []);

  const handleCreateTournament = async (e: React.FormEvent) => {
    e.preventDefault();
    const startDate = new Date(newTournament.startDate);
    const endDate = new Date(newTournament.endDate);
    if (!newTournament.sportId || !newTournament.city.trim() || !Number.isFinite(startDate.getTime()) || !Number.isFinite(endDate.getTime()) || endDate <= startDate) {
      window.alert('Choose a sport, enter the city, and provide a valid tournament start/end time.');
      return;
    }

    setSubmittingTournament(true);
    try {
      await tournamentsService.createTournament({
        ...newTournament,
        startDate: startDate.toISOString(),
        endDate: endDate.toISOString(),
      });
      setIsAddModalOpen(false);
      setNewTournament({ name: '', location: '', city: '', startDate: '', endDate: '', entryFee: 0, sportId: sports[0]?.id || '' });
      fetchTournaments();
    } catch (err: any) {
      console.error('Failed to create tournament:', err);
      window.alert(err.response?.data?.message || 'Failed to create tournament.');
    } finally {
      setSubmittingTournament(false);
    }
  };

  const handleOpenDetail = (t: Tournament) => {
    setSelectedTournament(t);
    setIsModalOpen(true);
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Tournament Management</h2>
          <p className="text-xs text-slate-400 mt-1">Audit tournament brackets, formats, and standings.</p>
        </div>
        <Button onClick={() => setIsAddModalOpen(true)}>
          <Plus className="w-4 h-4 mr-1.5" /> Add New Tournament
        </Button>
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
                  <th className="py-3 px-4 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60">
                {tournaments.map((t) => (
                  <tr
                    key={t.id}
                    onClick={() => handleOpenDetail(t)}
                    className="hover:bg-slate-800/40 cursor-pointer transition-colors"
                  >
                    <td className="py-3 px-4 font-semibold text-slate-100 flex items-center gap-2">
                      <span>{t.name}</span>
                    </td>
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
                    <td className="py-3 px-4 text-right">
                      <div className="flex items-center justify-end gap-2">
                        <button
                          onClick={(e) => {
                            e.stopPropagation();
                            handleOpenDetail(t);
                          }}
                          className="px-3 py-1.5 bg-indigo-600/90 hover:bg-indigo-500 text-white font-semibold rounded-lg text-xs flex items-center gap-1.5 transition-colors"
                        >
                          <Eye className="w-3.5 h-3.5" />
                          <span>View Registrations & Fixtures</span>
                        </button>
                        <button
                          onClick={(e) => {
                            e.stopPropagation();
                            handleDeleteTournament(t);
                          }}
                          disabled={deletingId === t.id}
                          className="px-2.5 py-1.5 bg-rose-500/10 hover:bg-rose-500/25 text-rose-400 hover:text-rose-300 border border-rose-500/30 rounded-lg text-xs flex items-center gap-1 font-semibold transition-colors disabled:opacity-50"
                          title="Delete Tournament"
                        >
                          <Trash2 className="w-3.5 h-3.5" />
                          <span>Delete</span>
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>

      <TournamentDetailModal
        tournament={selectedTournament}
        isOpen={isModalOpen}
        onClose={() => setIsModalOpen(false)}
        onRefresh={fetchTournaments}
      />

      {/* Add Tournament Modal */}
      <Modal isOpen={isAddModalOpen} onClose={() => setIsAddModalOpen(false)} title="Add New Tournament / Event">
        <form onSubmit={handleCreateTournament} className="space-y-4">
          <div>
            <label className="block text-xs text-slate-400 mb-1">Tournament Title *</label>
            <input
              type="text"
              required
              value={newTournament.name}
              onChange={(e) => setNewTournament({ ...newTournament, name: e.target.value })}
              placeholder="e.g. All-India Badminton Open 2026"
              className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
            />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div>
            <label className="block text-xs text-slate-400 mb-1">Venue / Location</label>
              <input
                type="text"
                value={newTournament.location}
                onChange={(e) => setNewTournament({ ...newTournament, location: e.target.value })}
                className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
              />
            </div>
            <div>
            <label className="block text-xs text-slate-400 mb-1">City</label>
            <input
              type="text"
              required
              value={newTournament.city}
              onChange={(e) => setNewTournament({ ...newTournament, city: e.target.value })}
              className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
            />
          </div>
          </div>
          <div className="grid grid-cols-2 gap-3">
          <div>
            <label className="block text-xs text-slate-400 mb-1">Sport *</label>
            <select
              required
              value={newTournament.sportId}
              onChange={(e) => setNewTournament({ ...newTournament, sportId: e.target.value })}
              className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
            >
              <option value="">Select sport</option>
              {sports.map((sport) => <option key={sport.id} value={sport.id}>{sport.name}</option>)}
            </select>
          </div>
          <div>
            <label className="block text-xs text-slate-400 mb-1">Entry Fee (₹)</label>
              <input
                type="number"
              min="0"
              value={newTournament.entryFee}
              onChange={(e) => setNewTournament({ ...newTournament, entryFee: Number(e.target.value) })}
                className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
              />
            </div>
          </div>
          <div className="grid grid-cols-2 gap-3">
          <div>
            <label className="block text-xs text-slate-400 mb-1">Starts *</label>
            <input
              type="datetime-local"
              required
              value={newTournament.startDate}
              onChange={(e) => setNewTournament({ ...newTournament, startDate: e.target.value })}
              className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
            />
          </div>
          <div>
            <label className="block text-xs text-slate-400 mb-1">Ends *</label>
            <input
              type="datetime-local"
              required
              value={newTournament.endDate}
              onChange={(e) => setNewTournament({ ...newTournament, endDate: e.target.value })}
              className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
            />
          </div>
          </div>
          <div className="flex justify-end gap-2 pt-2">
            <Button variant="ghost" type="button" onClick={() => setIsAddModalOpen(false)}>
              Cancel
            </Button>
            <Button variant="primary" type="submit" disabled={submittingTournament || sports.length === 0}>
              {submittingTournament ? 'Creating...' : 'Create Tournament'}
            </Button>
          </div>
        </form>
      </Modal>
    </div>
  );
};
