import React, { useState } from 'react';
import { achievementsService } from '../../services/achievements.service';
import { sportsService } from '../../services/sports.service';
import { useToast } from '../../context/ToastContext';
import { useStaleSafeFetch } from '../../hooks/useStaleSafeFetch';
import { PageHeader } from '../../components/common/PageHeader';
import { DataTable, DataTableColumn } from '../../components/common/DataTable';
import { StatusBadge } from '../../components/common/StatusBadge';
import { Button } from '../../components/common/Button';
import { Modal } from '../../components/common/Modal';
import { Award, Plus, RefreshCw } from 'lucide-react';

export const AchievementsListPage: React.FC = () => {
  const { toast } = useToast();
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

  const { data, loading, isRefreshing, error, refresh } = useStaleSafeFetch<{
    achievements: any[];
    sports: any[];
  }>(
    async () => {
      const [achData, sportsData] = await Promise.all([
        achievementsService.getAchievements(),
        sportsService.getSports(),
      ]);
      return {
        achievements: Array.isArray(achData) ? achData : [],
        sports: Array.isArray(sportsData) ? sportsData : [],
      };
    },
    [],
  );

  const achievements = data?.achievements || [];
  const sports = data?.sports || [];

  const handleCreateAchievement = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    try {
      await achievementsService.createAchievement({
        ...newAch,
        sportId: newAch.sportId || undefined,
      });
      toast.success(`Achievement "${newAch.name}" created.`);
      setIsModalOpen(false);
      setNewAch({ sportId: '', name: '', description: '', criteriaType: 'RUNS', criteriaValue: 100, icon: '' });
      refresh();
    } catch (err: any) {
      toast.error(err?.response?.data?.message || 'Failed to create achievement.');
    } finally {
      setSubmitting(false);
    }
  };

  const columns: DataTableColumn<any>[] = [
    {
      key: 'name',
      header: 'Achievement',
      render: (a) => (
        <div className="flex items-center gap-2 font-medium text-ink-primary">
          <Award className="w-4 h-4 text-amber-500 shrink-0" />
          <span>{a.name}</span>
        </div>
      ),
    },
    {
      key: 'description',
      header: 'Description',
      render: (a) => <span className="text-ink-muted">{a.description}</span>,
    },
    {
      key: 'criteriaType',
      header: 'Criteria',
      render: (a) => <StatusBadge status={a.criteriaType} />,
    },
    {
      key: 'criteriaValue',
      header: 'Target',
      align: 'right',
      render: (a) => (
        <span className="font-mono font-semibold text-brand tabular-nums">
          {Number(a.criteriaValue).toLocaleString('en-IN')}
        </span>
      ),
    },
  ];

  return (
    <div className="space-y-4">
      <PageHeader
        title="Achievements"
        subtitle="Server-validated sports and platform achievement criteria."
        actions={
          <>
            <Button variant="secondary" size="sm" onClick={refresh} disabled={isRefreshing} className="gap-1.5">
              <RefreshCw className={`w-3.5 h-3.5 ${isRefreshing ? 'animate-spin' : ''}`} />
              Refresh
            </Button>
            <Button size="sm" onClick={() => setIsModalOpen(true)} className="gap-1.5">
              <Plus className="w-3.5 h-3.5" /> Create Achievement
            </Button>
          </>
        }
      />

      {error && !data ? (
        <div className="p-4 bg-rose-500/10 border border-rose-500/20 rounded-xl flex items-center justify-between text-xs text-rose-600 dark:text-rose-400">
          <span>{error}</span>
          <Button variant="outline" size="sm" onClick={refresh}>Retry</Button>
        </div>
      ) : (
        <DataTable
          columns={columns}
          data={achievements}
          keyExtractor={(a) => a.id}
          loading={loading}
          isRefreshing={isRefreshing}
          emptyTitle="No achievements configured"
          emptyDescription="Create an achievement milestone to reward players."
        />
      )}

      <Modal isOpen={isModalOpen} onClose={() => setIsModalOpen(false)} title="Create New Achievement">
        <form onSubmit={handleCreateAchievement} className="space-y-3.5 text-xs">
          <div>
            <label className="block text-ink-secondary font-medium mb-1">Achievement Name</label>
            <input
              type="text"
              value={newAch.name}
              onChange={(e) => setNewAch({ ...newAch, name: e.target.value })}
              placeholder="e.g. Century Striker"
              className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              required
            />
          </div>
          {sports.length > 0 && (
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Sport (Optional)</label>
              <select
                value={newAch.sportId}
                onChange={(e) => setNewAch({ ...newAch, sportId: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              >
                <option value="">All Sports / Platform-wide</option>
                {sports.map((s) => (
                  <option key={s.id} value={s.id}>{s.name}</option>
                ))}
              </select>
            </div>
          )}
          <div>
            <label className="block text-ink-secondary font-medium mb-1">Description</label>
            <textarea
              value={newAch.description}
              onChange={(e) => setNewAch({ ...newAch, description: e.target.value })}
              placeholder="Score 100 runs in a single match..."
              className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              rows={2}
              required
            />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Criteria Type</label>
              <select
                value={newAch.criteriaType}
                onChange={(e) => setNewAch({ ...newAch, criteriaType: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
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
              <label className="block text-ink-secondary font-medium mb-1">Target Value</label>
              <input
                type="number"
                value={newAch.criteriaValue}
                onChange={(e) => setNewAch({ ...newAch, criteriaValue: parseInt(e.target.value, 10) || 1 })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
                required
              />
            </div>
          </div>
          <div className="flex justify-end gap-2 pt-3 border-t border-line">
            <Button variant="outline" type="button" onClick={() => setIsModalOpen(false)}>Cancel</Button>
            <Button type="submit" isLoading={submitting}>Create Achievement</Button>
          </div>
        </form>
      </Modal>
    </div>
  );
};
