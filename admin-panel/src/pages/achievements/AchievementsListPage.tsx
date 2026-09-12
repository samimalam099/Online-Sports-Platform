import React, { useEffect, useState } from 'react';
import { achievementsService } from '../../services/achievements.service';
import { sportsService } from '../../services/sports.service';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { Modal } from '../../components/common/Modal';
import { TableSkeleton } from '../../components/common/Skeleton';
import { Award, Plus } from 'lucide-react';

export const AchievementsListPage: React.FC = () => {
  const [achievements, setAchievements] = useState<any[]>([]);
  const [sports, setSports] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);

  // Modal State
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [newAch, setNewAch] = useState({
    sportId: '',
    name: '',
    description: '',
    criteriaType: 'RUNS',
    criteriaValue: 100,
    icon: '',
  });
  const [submitting, setSubmitting] = useState(false);

  const fetchData = async () => {
    setLoading(true);
    try {
      const [achData, sportsData] = await Promise.all([
        achievementsService.getAchievements(),
        sportsService.getSports(),
      ]);
      setAchievements(Array.isArray(achData) ? achData : []);
      setSports(Array.isArray(sportsData) ? sportsData : []);
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchData();
  }, []);

  const handleCreateAchievement = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    try {
      await achievementsService.createAchievement({
        ...newAch,
        sportId: newAch.sportId || undefined,
      });
      setIsModalOpen(false);
      fetchData();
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
          <h2 className="text-xl font-bold text-slate-100">Achievement Engine & Criteria</h2>
          <p className="text-xs text-slate-400 mt-1">Configure server-validated sports & platform achievement definitions.</p>
        </div>
        <Button onClick={() => setIsModalOpen(true)}>
          <Plus className="w-4 h-4 mr-1.5" /> Create Achievement
        </Button>
      </div>

      <Card title="Achievement Catalog">
        {loading ? (
          <TableSkeleton />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs text-slate-300">
              <thead className="bg-slate-950/60 text-slate-400 uppercase tracking-wider text-[10px]">
                <tr>
                  <th className="py-3 px-4">Achievement Name</th>
                  <th className="py-3 px-4">Description</th>
                  <th className="py-3 px-4">Criteria Type</th>
                  <th className="py-3 px-4">Required Target</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60">
                {achievements.map((a) => (
                  <tr key={a.id} className="hover:bg-slate-800/40">
                    <td className="py-3 px-4 font-semibold text-slate-100 flex items-center gap-2">
                      <Award className="w-4 h-4 text-amber-400 shrink-0" />
                      <span>{a.name}</span>
                    </td>
                    <td className="py-3 px-4 text-slate-400">{a.description}</td>
                    <td className="py-3 px-4">
                      <Badge variant="info">{a.criteriaType}</Badge>
                    </td>
                    <td className="py-3 px-4 font-mono text-emerald-400">{a.criteriaValue}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>

      {/* Modal */}
      <Modal isOpen={isModalOpen} onClose={() => setIsModalOpen(false)} title="Create New Achievement">
        <form onSubmit={handleCreateAchievement} className="space-y-4 text-xs">
          <div>
            <label className="block text-slate-300 font-medium mb-1">Achievement Name</label>
            <input
              type="text"
              value={newAch.name}
              onChange={(e) => setNewAch({ ...newAch, name: e.target.value })}
              placeholder="e.g. Century Striker"
              className="w-full bg-slate-950 border border-slate-800 rounded-lg p-2.5 text-slate-200"
              required
            />
          </div>
          <div>
            <label className="block text-slate-300 font-medium mb-1">Description</label>
            <textarea
              value={newAch.description}
              onChange={(e) => setNewAch({ ...newAch, description: e.target.value })}
              placeholder="Score 100 runs in a single match..."
              className="w-full bg-slate-950 border border-slate-800 rounded-lg p-2.5 text-slate-200"
              rows={2}
              required
            />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className="block text-slate-300 font-medium mb-1">Criteria Type</label>
              <select
                value={newAch.criteriaType}
                onChange={(e) => setNewAch({ ...newAch, criteriaType: e.target.value })}
                className="w-full bg-slate-950 border border-slate-800 rounded-lg p-2.5 text-slate-200"
              >
                <option value="RUNS">RUNS</option>
                <option value="WICKETS">WICKETS</option>
                <option value="GOALS">GOALS</option>
                <option value="MATCHES_PLAYED">MATCHES_PLAYED</option>
                <option value="MATCH_WIN">MATCH_WIN</option>
                <option value="TOURNAMENT_WIN">TOURNAMENT_WIN</option>
              </select>
            </div>
            <div>
              <label className="block text-slate-300 font-medium mb-1">Target Value</label>
              <input
                type="number"
                value={newAch.criteriaValue}
                onChange={(e) => setNewAch({ ...newAch, criteriaValue: parseInt(e.target.value, 10) })}
                className="w-full bg-slate-950 border border-slate-800 rounded-lg p-2.5 text-slate-200"
                required
              />
            </div>
          </div>
          <div className="flex justify-end gap-3 pt-4 border-t border-slate-800">
            <Button variant="outline" onClick={() => setIsModalOpen(false)}>Cancel</Button>
            <Button type="submit" isLoading={submitting}>Create Achievement</Button>
          </div>
        </form>
      </Modal>
    </div>
  );
};
