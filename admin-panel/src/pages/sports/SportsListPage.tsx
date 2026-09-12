import React, { useEffect, useState } from 'react';
import { sportsService } from '../../services/sports.service';
import { Sport, GameRule } from '../../types/sport';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { TableSkeleton } from '../../components/common/Skeleton';
import { Modal } from '../../components/common/Modal';
import { Plus, Trophy, BookOpen } from 'lucide-react';

export const SportsListPage: React.FC = () => {
  const [sports, setSports] = useState<Sport[]>([]);
  const [rules, setRules] = useState<GameRule[]>([]);
  const [loading, setLoading] = useState(true);

  // Modal State
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [newSport, setNewSport] = useState({
    name: '',
    slug: '',
    description: '',
    icon: '',
    isTeamSport: true,
    minPlayers: 1,
    maxPlayers: 22,
  });
  const [submitting, setSubmitting] = useState(false);

  const fetchSportsData = async () => {
    setLoading(true);
    try {
      const [sportsData, rulesData] = await Promise.all([
        sportsService.getSports(),
        sportsService.getGameRules(),
      ]);
      setSports(Array.isArray(sportsData) ? sportsData : []);
      setRules(Array.isArray(rulesData) ? rulesData : []);
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchSportsData();
  }, []);

  const handleCreateSport = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    try {
      await sportsService.createSport({
        ...newSport,
        slug: newSport.slug || newSport.name.toLowerCase().replace(/\s+/g, '-'),
      });
      setIsModalOpen(false);
      fetchSportsData();
    } catch (err) {
      console.error(err);
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Sports & Game Rules Management</h2>
          <p className="text-xs text-slate-400 mt-1">Manage master sports catalog and official game rules.</p>
        </div>
        <Button onClick={() => setIsModalOpen(true)}>
          <Plus className="w-4 h-4 mr-1.5" /> Add New Sport
        </Button>
      </div>

      {/* Sports Cards Grid */}
      {loading ? (
        <TableSkeleton />
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          {sports.map((s) => (
            <Card key={s.id} className="space-y-3">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-2">
                  <div className="p-2 bg-blue-600/10 text-blue-400 rounded-xl">
                    <Trophy className="w-5 h-5" />
                  </div>
                  <h3 className="font-bold text-slate-100">{s.name}</h3>
                </div>
                <Badge variant={s.isActive ? 'success' : 'neutral'}>
                  {s.isActive ? 'Active' : 'Inactive'}
                </Badge>
              </div>
              <p className="text-xs text-slate-400 line-clamp-2">{s.description || 'No description provided.'}</p>
              <div className="pt-2 border-t border-slate-800/80 flex items-center justify-between text-[11px] text-slate-400">
                <span>Format: {s.isTeamSport ? 'Team Sport' : 'Individual'}</span>
                <span>Players: {s.minPlayers} - {s.maxPlayers}</span>
              </div>
            </Card>
          ))}
        </div>
      )}

      {/* Game Rules Section */}
      <Card title="Official Game Rules Catalog" subtitle="Data-driven rules enforced across matches">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-xs text-slate-300">
            <thead className="bg-slate-950/60 text-slate-400 uppercase tracking-wider text-[10px]">
              <tr>
                <th className="py-3 px-4">Rule Title</th>
                <th className="py-3 px-4">Description</th>
                <th className="py-3 px-4">Rule Type</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-800/60">
              {rules.map((r) => (
                <tr key={r.id} className="hover:bg-slate-800/40">
                  <td className="py-3 px-4 font-semibold text-slate-100">{r.title}</td>
                  <td className="py-3 px-4 text-slate-400">{r.description}</td>
                  <td className="py-3 px-4">
                    <Badge variant="info">{r.ruleType}</Badge>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </Card>

      {/* Create Sport Modal */}
      <Modal isOpen={isModalOpen} onClose={() => setIsModalOpen(false)} title="Add New Sport">
        <form onSubmit={handleCreateSport} className="space-y-4 text-xs">
          <div>
            <label className="block text-slate-300 font-medium mb-1">Sport Name</label>
            <input
              type="text"
              value={newSport.name}
              onChange={(e) => setNewSport({ ...newSport, name: e.target.value })}
              placeholder="e.g. Badminton"
              className="w-full bg-slate-950 border border-slate-800 rounded-lg p-2.5 text-slate-200"
              required
            />
          </div>
          <div>
            <label className="block text-slate-300 font-medium mb-1">Description</label>
            <textarea
              value={newSport.description}
              onChange={(e) => setNewSport({ ...newSport, description: e.target.value })}
              placeholder="Brief overview of rules and objective..."
              className="w-full bg-slate-950 border border-slate-800 rounded-lg p-2.5 text-slate-200"
              rows={3}
            />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className="block text-slate-300 font-medium mb-1">Min Players</label>
              <input
                type="number"
                value={newSport.minPlayers}
                onChange={(e) => setNewSport({ ...newSport, minPlayers: parseInt(e.target.value, 10) })}
                className="w-full bg-slate-950 border border-slate-800 rounded-lg p-2.5 text-slate-200"
              />
            </div>
            <div>
              <label className="block text-slate-300 font-medium mb-1">Max Players</label>
              <input
                type="number"
                value={newSport.maxPlayers}
                onChange={(e) => setNewSport({ ...newSport, maxPlayers: parseInt(e.target.value, 10) })}
                className="w-full bg-slate-950 border border-slate-800 rounded-lg p-2.5 text-slate-200"
              />
            </div>
          </div>
          <div className="flex justify-end gap-3 pt-4 border-t border-slate-800">
            <Button variant="outline" onClick={() => setIsModalOpen(false)}>Cancel</Button>
            <Button type="submit" isLoading={submitting}>Create Sport</Button>
          </div>
        </form>
      </Modal>
    </div>
  );
};
