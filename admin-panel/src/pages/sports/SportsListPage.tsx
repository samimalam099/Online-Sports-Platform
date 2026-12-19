import React, { useState } from 'react';
import { sportsService } from '../../services/sports.service';
import { Sport, GameRule } from '../../types/sport';
import { useToast } from '../../context/ToastContext';
import { useStaleSafeFetch } from '../../hooks/useStaleSafeFetch';
import { PageHeader } from '../../components/common/PageHeader';
import { DataTable, DataTableColumn } from '../../components/common/DataTable';
import { StatusBadge } from '../../components/common/StatusBadge';
import { Card } from '../../components/common/Card';
import { Button } from '../../components/common/Button';
import { Modal } from '../../components/common/Modal';
import { Skeleton } from '../../components/common/Skeleton';
import { Plus, Trophy, RefreshCw } from 'lucide-react';

export const SportsListPage: React.FC = () => {
  const { toast } = useToast();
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

  const { data, loading, isRefreshing, error, refresh } = useStaleSafeFetch<{
    sports: Sport[];
    rules: GameRule[];
  }>(
    async () => {
      const [sportsData, rulesData] = await Promise.all([
        sportsService.getSports(),
        sportsService.getGameRules(),
      ]);
      return {
        sports: Array.isArray(sportsData) ? sportsData : [],
        rules: Array.isArray(rulesData) ? rulesData : [],
      };
    },
    [],
  );

  const sports = data?.sports || [];
  const rules = data?.rules || [];

  const handleCreateSport = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    try {
      await sportsService.createSport({
        ...newSport,
        slug: newSport.slug || newSport.name.toLowerCase().replace(/\s+/g, '-'),
      });
      toast.success(`Sport "${newSport.name}" added to catalog.`);
      setIsModalOpen(false);
      setNewSport({ name: '', slug: '', description: '', icon: '', isTeamSport: true, minPlayers: 1, maxPlayers: 22 });
      refresh();
    } catch (err: any) {
      toast.error(err?.response?.data?.message || 'Failed to create sport.');
    } finally {
      setSubmitting(false);
    }
  };

  const ruleColumns: DataTableColumn<GameRule>[] = [
    {
      key: 'title',
      header: 'Rule Title',
      render: (r) => <span className="font-medium text-ink-primary">{r.title}</span>,
    },
    {
      key: 'description',
      header: 'Description',
      render: (r) => <span className="text-ink-muted">{r.description}</span>,
    },
    {
      key: 'ruleType',
      header: 'Type',
      align: 'right',
      render: (r) => <StatusBadge status={r.ruleType} />,
    },
  ];

  return (
    <div className="space-y-5">
      <PageHeader
        title="Sports & Rules"
        subtitle="Master sports catalog and official game rules."
        actions={
          <>
            <Button variant="secondary" size="sm" onClick={refresh} disabled={isRefreshing} className="gap-1.5">
              <RefreshCw className={`w-3.5 h-3.5 ${isRefreshing ? 'animate-spin' : ''}`} />
              Refresh
            </Button>
            <Button size="sm" onClick={() => setIsModalOpen(true)} className="gap-1.5">
              <Plus className="w-3.5 h-3.5" /> Add Sport
            </Button>
          </>
        }
      />

      {error && !data ? (
        <div className="p-4 bg-rose-500/10 border border-rose-500/20 rounded-xl flex items-center justify-between text-xs text-rose-600 dark:text-rose-400">
          <span>{error}</span>
          <Button variant="outline" size="sm" onClick={refresh}>Retry</Button>
        </div>
      ) : loading && !data ? (
        <div className="grid grid-cols-1 md:grid-cols-3 gap-3">
          {Array.from({ length: 6 }).map((_, i) => (
            <Skeleton key={i} className="h-28 w-full rounded-xl" />
          ))}
        </div>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3">
          {sports.map((s) => (
            <Card key={s.id} className="space-y-2.5 p-4">
              <div className="flex items-center justify-between gap-2">
                <div className="flex items-center gap-2 min-w-0">
                  <div className="p-1.5 bg-brand-soft text-brand rounded-lg shrink-0">
                    <Trophy className="w-4 h-4" />
                  </div>
                  <h3 className="text-sm font-semibold text-ink-primary truncate">{s.name}</h3>
                </div>
                <StatusBadge status={s.isActive ? 'ACTIVE' : 'INACTIVE'} />
              </div>
              <p className="text-xs text-ink-muted line-clamp-2">{s.description || 'No description provided.'}</p>
              <div className="pt-2 border-t border-line flex items-center justify-between text-[11px] text-ink-muted">
                <span>{s.isTeamSport ? 'Team Sport' : 'Individual'}</span>
                <span className="tabular-nums">Players: {s.minPlayers}–{s.maxPlayers}</span>
              </div>
            </Card>
          ))}
        </div>
      )}

      <div className="space-y-2.5">
        <h2 className="text-xs font-semibold uppercase tracking-wider text-ink-muted">
          Official Game Rules ({rules.length})
        </h2>
        <DataTable
          columns={ruleColumns}
          data={rules}
          keyExtractor={(r) => r.id}
          loading={loading && !data}
          isRefreshing={isRefreshing}
          emptyTitle="No game rules configured"
          emptyDescription="Game rules defined for sports will appear here."
        />
      </div>

      <Modal isOpen={isModalOpen} onClose={() => setIsModalOpen(false)} title="Add New Sport">
        <form onSubmit={handleCreateSport} className="space-y-3.5 text-xs">
          <div>
            <label className="block text-ink-secondary font-medium mb-1">Sport Name</label>
            <input
              type="text"
              value={newSport.name}
              onChange={(e) => setNewSport({ ...newSport, name: e.target.value })}
              placeholder="e.g. Badminton"
              className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              required
            />
          </div>
          <div>
            <label className="block text-ink-secondary font-medium mb-1">Description</label>
            <textarea
              value={newSport.description}
              onChange={(e) => setNewSport({ ...newSport, description: e.target.value })}
              placeholder="Brief overview of rules and objective..."
              className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              rows={3}
            />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Min Players</label>
              <input
                type="number"
                value={newSport.minPlayers}
                onChange={(e) => setNewSport({ ...newSport, minPlayers: parseInt(e.target.value, 10) || 1 })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Max Players</label>
              <input
                type="number"
                value={newSport.maxPlayers}
                onChange={(e) => setNewSport({ ...newSport, maxPlayers: parseInt(e.target.value, 10) || 2 })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
          </div>
          <div className="flex justify-end gap-2 pt-3 border-t border-line">
            <Button variant="outline" type="button" onClick={() => setIsModalOpen(false)}>Cancel</Button>
            <Button type="submit" isLoading={submitting}>Create Sport</Button>
          </div>
        </form>
      </Modal>
    </div>
  );
};
