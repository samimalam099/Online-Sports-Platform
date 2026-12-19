import React, { Suspense, lazy, useEffect, useState } from 'react';
import { tournamentsService } from '../../services/tournaments.service';
import { sportsApi } from '../../api/sports.api';
import { Tournament } from '../../types/tournament';
import { Sport } from '../../types/sport';
import { useToast } from '../../context/ToastContext';
import { useStaleSafeFetch } from '../../hooks/useStaleSafeFetch';
import { PageHeader } from '../../components/common/PageHeader';
import { DataTable, DataTableColumn } from '../../components/common/DataTable';
import { StatusBadge } from '../../components/common/StatusBadge';
import { Pagination } from '../../components/common/Pagination';
import { Button } from '../../components/common/Button';
import { Modal } from '../../components/common/Modal';
import { formatDate, formatINR } from '../../utils/formatters';
import { Eye, Plus, Trash2, RefreshCw } from 'lucide-react';

const LazyTournamentDetailModal = lazy(() =>
  import('./TournamentDetailModal').then((m) => ({ default: m.TournamentDetailModal })),
);

export const TournamentsListPage: React.FC = () => {
  const { toast, confirm } = useToast();
  const [page, setPage] = useState(1);
  const limit = 15;
  const [selectedTournament, setSelectedTournament] = useState<Tournament | null>(null);
  const [isModalOpen, setIsModalOpen] = useState(false);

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

  useEffect(() => {
    sportsApi
      .getSports()
      .then((items: Sport[]) => {
        setSports(items);
        setNewTournament((current) => ({
          ...current,
          sportId: current.sportId || items[0]?.id || '',
        }));
      })
      .catch(() => {
        toast.error('Could not load sports. Please retry before creating a tournament.');
      });
  }, []); // eslint-disable-line react-hooks/exhaustive-deps

  const { data, loading, isRefreshing, error, refresh } = useStaleSafeFetch<{
    items: Tournament[];
    meta: { page: number; limit: number; total: number; totalPages: number };
  }>(
    async () => {
      const res = await tournamentsService.getTournaments({ page, limit });
      return {
        items: Array.isArray(res.data) ? res.data : [],
        meta: res.meta || { page, limit, total: 0, totalPages: 1 },
      };
    },
    [page],
  );

  const tournaments = data?.items || [];
  const meta = data?.meta || { page, limit, total: 0, totalPages: 1 };

  const handleDeleteTournament = async (t: Tournament) => {
    const ok = await confirm({
      title: 'Delete Tournament',
      message: `Are you sure you want to permanently delete tournament "${t.name}"? This action cannot be undone.`,
      confirmText: 'Delete Tournament',
      confirmVariant: 'danger',
    });
    if (!ok) return;

    setDeletingId(t.id);
    try {
      await tournamentsService.deleteTournament(t.id);
      toast.success(`Tournament "${t.name}" deleted.`);
      refresh();
    } catch (err: any) {
      toast.error('Failed to delete tournament: ' + (err.response?.data?.message || err.message || err));
    } finally {
      setDeletingId(null);
    }
  };

  const handleCreateTournament = async (e: React.FormEvent) => {
    e.preventDefault();
    const startDate = new Date(newTournament.startDate);
    const endDate = new Date(newTournament.endDate);
    if (
      !newTournament.sportId ||
      !newTournament.city.trim() ||
      !Number.isFinite(startDate.getTime()) ||
      !Number.isFinite(endDate.getTime()) ||
      endDate <= startDate
    ) {
      toast.error('Choose a sport, enter the city, and provide a valid tournament start/end time.');
      return;
    }

    setSubmittingTournament(true);
    try {
      await tournamentsService.createTournament({
        ...newTournament,
        startDate: startDate.toISOString(),
        endDate: endDate.toISOString(),
      });
      toast.success('Tournament created successfully!');
      setIsAddModalOpen(false);
      setNewTournament({
        name: '',
        location: '',
        city: '',
        startDate: '',
        endDate: '',
        entryFee: 0,
        sportId: sports[0]?.id || '',
      });
      refresh();
    } catch (err: any) {
      toast.error(err.response?.data?.message || 'Failed to create tournament.');
    } finally {
      setSubmittingTournament(false);
    }
  };

  const columns: DataTableColumn<Tournament>[] = [
    {
      key: 'name',
      header: 'Tournament',
      render: (t) => (
        <div>
          <div className="font-medium text-ink-primary">{t.name}</div>
          <div className="text-[11px] text-ink-muted">{t.city || t.location || 'TBD'}</div>
        </div>
      ),
    },
    {
      key: 'sport',
      header: 'Sport',
      render: (t) => <span className="text-ink-secondary">{t.sport?.name || 'General'}</span>,
    },
    {
      key: 'dates',
      header: 'Dates',
      render: (t) => (
        <span className="tabular-nums text-ink-muted">
          {formatDate(t.startDate)} – {formatDate(t.endDate)}
        </span>
      ),
    },
    {
      key: 'fee',
      header: 'Entry Fee',
      align: 'right',
      render: (t) => (
        <span className="font-semibold tabular-nums text-ink-primary">
          {formatINR(t.entryFee)}
        </span>
      ),
    },
    {
      key: 'status',
      header: 'Status',
      render: (t) => <StatusBadge status={t.status} />,
    },
    {
      key: 'actions',
      header: 'Actions',
      align: 'right',
      render: (t) => (
        <div className="flex items-center justify-end gap-1.5" onClick={(e) => e.stopPropagation()}>
          <Button
            variant="outline"
            size="sm"
            onClick={() => {
              setSelectedTournament(t);
              setIsModalOpen(true);
            }}
            className="gap-1"
          >
            <Eye className="w-3.5 h-3.5" /> Manage
          </Button>
          <button
            type="button"
            disabled={deletingId === t.id}
            onClick={() => handleDeleteTournament(t)}
            title="Delete Tournament"
            aria-label={`Delete ${t.name}`}
            className="p-1.5 text-ink-muted hover:text-rose-600 dark:hover:text-rose-400 hover:bg-rose-500/10 rounded-lg transition-colors"
          >
            <Trash2 className="w-3.5 h-3.5" />
          </button>
        </div>
      ),
    },
  ];

  return (
    <div className="space-y-4">
      <PageHeader
        title="Tournaments"
        subtitle="Manage brackets, team registrations, fixtures, and standings."
        actions={
          <>
            <Button variant="secondary" size="sm" onClick={refresh} disabled={isRefreshing} className="gap-1.5">
              <RefreshCw className={`w-3.5 h-3.5 ${isRefreshing ? 'animate-spin' : ''}`} />
              Refresh
            </Button>
            <Button size="sm" onClick={() => setIsAddModalOpen(true)} className="gap-1.5">
              <Plus className="w-3.5 h-3.5" /> Create Tournament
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
          data={tournaments}
          keyExtractor={(t) => t.id}
          loading={loading}
          isRefreshing={isRefreshing}
          emptyTitle="No tournaments found"
          emptyDescription="Create a tournament to start accepting team registrations."
          onRowClick={(t) => {
            setSelectedTournament(t);
            setIsModalOpen(true);
          }}
          footer={
            <Pagination
              page={meta.page}
              totalPages={meta.totalPages}
              total={meta.total}
              limit={meta.limit}
              onPageChange={setPage}
            />
          }
        />
      )}

      {isModalOpen && (
        <Suspense fallback={null}>
          <LazyTournamentDetailModal
            tournament={selectedTournament}
            isOpen={isModalOpen}
            onClose={() => setIsModalOpen(false)}
            onRefresh={refresh}
          />
        </Suspense>
      )}

      <Modal isOpen={isAddModalOpen} onClose={() => setIsAddModalOpen(false)} title="Create Tournament">
        <form onSubmit={handleCreateTournament} className="space-y-3.5 text-xs">
          <div>
            <label className="block text-ink-secondary font-medium mb-1">Tournament Name *</label>
            <input
              type="text"
              required
              value={newTournament.name}
              onChange={(e) => setNewTournament({ ...newTournament, name: e.target.value })}
              className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
            />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Sport *</label>
              <select
                required
                value={newTournament.sportId}
                onChange={(e) => setNewTournament({ ...newTournament, sportId: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              >
                {sports.map((s) => (
                  <option key={s.id} value={s.id}>{s.name}</option>
                ))}
              </select>
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">City *</label>
              <input
                type="text"
                required
                value={newTournament.city}
                onChange={(e) => setNewTournament({ ...newTournament, city: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
          </div>
          <div>
            <label className="block text-ink-secondary font-medium mb-1">Venue / Location</label>
            <input
              type="text"
              value={newTournament.location}
              onChange={(e) => setNewTournament({ ...newTournament, location: e.target.value })}
              className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
            />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Start Date *</label>
              <input
                type="datetime-local"
                required
                value={newTournament.startDate}
                onChange={(e) => setNewTournament({ ...newTournament, startDate: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">End Date *</label>
              <input
                type="datetime-local"
                required
                value={newTournament.endDate}
                onChange={(e) => setNewTournament({ ...newTournament, endDate: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
          </div>
          <div>
            <label className="block text-ink-secondary font-medium mb-1">Entry Fee (₹)</label>
            <input
              type="number"
              min="0"
              value={newTournament.entryFee}
              onChange={(e) => setNewTournament({ ...newTournament, entryFee: Number(e.target.value) || 0 })}
              className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
            />
          </div>
          <div className="flex justify-end gap-2 pt-3 border-t border-line">
            <Button variant="outline" type="button" onClick={() => setIsAddModalOpen(false)}>Cancel</Button>
            <Button type="submit" isLoading={submittingTournament}>Create Tournament</Button>
          </div>
        </form>
      </Modal>
    </div>
  );
};
