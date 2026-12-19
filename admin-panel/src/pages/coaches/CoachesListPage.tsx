import React, { useEffect, useState } from 'react';
import { coachesService } from '../../services/coaches.service';
import { sportsApi } from '../../api/sports.api';
import { Coach } from '../../types/coach';
import { Sport } from '../../types/sport';
import { useToast } from '../../context/ToastContext';
import { useStaleSafeFetch } from '../../hooks/useStaleSafeFetch';
import { PageHeader } from '../../components/common/PageHeader';
import { FilterToolbar } from '../../components/common/FilterToolbar';
import { DataTable, DataTableColumn } from '../../components/common/DataTable';
import { StatusBadge } from '../../components/common/StatusBadge';
import { Pagination } from '../../components/common/Pagination';
import { Button } from '../../components/common/Button';
import { Modal } from '../../components/common/Modal';
import { formatINR } from '../../utils/formatters';
import { CheckCircle, XCircle, Plus, RefreshCw } from 'lucide-react';

export const CoachesListPage: React.FC = () => {
  const { toast } = useToast();
  const [sports, setSports] = useState<Sport[]>([]);
  const [verifiedFilter, setVerifiedFilter] = useState('');
  const [page, setPage] = useState(1);
  const limit = 15;

  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [newCoach, setNewCoach] = useState<{
    name: string;
    email: string;
    phone: string;
    sportId: string;
    specialization: string;
    experienceYears: number;
    hourlyRate: number;
    mode: 'ONLINE' | 'OFFLINE' | 'BOTH';
    onlineEnabled: boolean;
    offlineEnabled: boolean;
    city: string;
    state: string;
    locationAddress: string;
    qualification: string;
    certifications: string;
    bio: string;
    verificationStatus: 'VERIFIED' | 'PENDING' | 'REJECTED';
  }>({
    name: '',
    email: '',
    phone: '',
    sportId: '',
    specialization: '',
    experienceYears: 5,
    hourlyRate: 800,
    mode: 'BOTH',
    onlineEnabled: true,
    offlineEnabled: true,
    city: '',
    state: '',
    locationAddress: '',
    qualification: '',
    certifications: '',
    bio: '',
    verificationStatus: 'VERIFIED',
  });
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState<string | null>(null);

  useEffect(() => {
    sportsApi
      .getSports()
      .then((data) => {
        setSports(data);
        if (data.length > 0) {
          setNewCoach((prev) => ({ ...prev, sportId: prev.sportId || data[0].id }));
        }
      })
      .catch(() => {
        // handled gracefully when opening add modal
      });
  }, []);

  const { data, loading, isRefreshing, error, refresh } = useStaleSafeFetch<{
    items: Coach[];
    meta: { page: number; limit: number; total: number; totalPages: number };
  }>(
    async () => {
      const res = await coachesService.getCoaches({
        verified: verifiedFilter || undefined,
        page,
        limit,
      });
      return {
        items: Array.isArray(res.data) ? res.data : [],
        meta: res.meta || { page, limit, total: 0, totalPages: 1 },
      };
    },
    [page, verifiedFilter],
  );

  const coaches = data?.items || [];
  const meta = data?.meta || { page, limit, total: 0, totalPages: 1 };

  const handleVerify = async (id: string, status: 'APPROVED' | 'REJECTED') => {
    try {
      await coachesService.updateVerification(id, status);
      toast.success(`Coach ${status.toLowerCase()}.`);
      refresh();
    } catch {
      toast.error('Failed to update coach verification.');
    }
  };

  const handleCreateCoach = async (e: React.FormEvent) => {
    e.preventDefault();
    setFormError(null);
    if (!newCoach.name.trim()) {
      setFormError('Coach Name is required.');
      return;
    }
    if (!newCoach.specialization.trim()) {
      setFormError('Specialization / Role is required.');
      return;
    }
    setSubmitting(true);
    try {
      await coachesService.createCoach({
        ...newCoach,
        name: newCoach.name.trim(),
        email: newCoach.email.trim() || undefined,
        phone: newCoach.phone.trim() || undefined,
        sportId: newCoach.sportId || undefined,
        specialization: newCoach.specialization.trim(),
        city: newCoach.city.trim() || undefined,
        state: newCoach.state.trim() || undefined,
      });
      toast.success(`Coach profile "${newCoach.name.trim()}" created.`);
      setIsAddModalOpen(false);
      setNewCoach({
        name: '',
        email: '',
        phone: '',
        sportId: sports[0]?.id || '',
        specialization: '',
        experienceYears: 5,
        hourlyRate: 800,
        mode: 'BOTH',
        onlineEnabled: true,
        offlineEnabled: true,
        city: '',
        state: '',
        locationAddress: '',
        qualification: '',
        certifications: '',
        bio: '',
        verificationStatus: 'VERIFIED',
      });
      refresh();
    } catch (err: any) {
      const msg = err?.response?.data?.message || err?.message || 'Failed to create coach profile.';
      setFormError(Array.isArray(msg) ? msg.join(', ') : String(msg));
    } finally {
      setSubmitting(false);
    }
  };

  const columns: DataTableColumn<Coach>[] = [
    {
      key: 'name',
      header: 'Coach',
      render: (c) => (
        <div>
          <div className="font-medium text-ink-primary">{c.user?.name || 'Coach Profile'}</div>
          <div className="text-[11px] text-ink-muted">{c.user?.email || c.email || c.city || 'India'}</div>
        </div>
      ),
    },
    {
      key: 'sport',
      header: 'Sport & Specialization',
      render: (c) => (
        <div>
          <span className="font-medium text-brand">{c.sport?.name || 'General'}</span>
          <span className="text-ink-muted"> • {c.specialization}</span>
        </div>
      ),
    },
    {
      key: 'mode',
      header: 'Mode',
      render: (c) => <StatusBadge status="NEUTRAL" label={c.mode || 'BOTH'} />,
    },
    {
      key: 'exp',
      header: 'Experience',
      align: 'right',
      render: (c) => <span className="tabular-nums text-ink-secondary">{c.experienceYears} yrs</span>,
    },
    {
      key: 'rate',
      header: 'Hourly Rate',
      align: 'right',
      render: (c) => <span className="font-semibold tabular-nums text-ink-primary">{formatINR(c.hourlyRate)}</span>,
    },
    {
      key: 'status',
      header: 'Verification',
      render: (c) => <StatusBadge status={c.verificationStatus} />,
    },
    {
      key: 'actions',
      header: 'Actions',
      align: 'right',
      render: (c) => (
        <div className="flex items-center justify-end gap-1.5">
          {c.verificationStatus !== 'VERIFIED' && (
            <Button
              variant="outline"
              size="sm"
              onClick={() => handleVerify(c.id, 'APPROVED')}
              className="gap-1 text-brand border-brand/30 hover:bg-brand-soft"
            >
              <CheckCircle className="w-3 h-3" /> Verify
            </Button>
          )}
          {c.verificationStatus !== 'REJECTED' && (
            <Button
              variant="outline"
              size="sm"
              onClick={() => handleVerify(c.id, 'REJECTED')}
              className="gap-1 text-rose-600 dark:text-rose-400 border-rose-500/30 hover:bg-rose-500/10"
            >
              <XCircle className="w-3 h-3" /> Reject
            </Button>
          )}
        </div>
      ),
    },
  ];

  return (
    <div className="space-y-4">
      <PageHeader
        title="Coaches"
        subtitle="Create coach profiles and manage verification approvals."
        actions={
          <>
            <Button variant="secondary" size="sm" onClick={refresh} disabled={isRefreshing} className="gap-1.5">
              <RefreshCw className={`w-3.5 h-3.5 ${isRefreshing ? 'animate-spin' : ''}`} />
              Refresh
            </Button>
            <Button size="sm" onClick={() => setIsAddModalOpen(true)} className="gap-1.5">
              <Plus className="w-3.5 h-3.5" /> Add Coach
            </Button>
          </>
        }
      />

      <FilterToolbar
        hasActiveFilters={Boolean(verifiedFilter)}
        onClearFilters={() => {
          setVerifiedFilter('');
          setPage(1);
        }}
        filters={
          <select
            value={verifiedFilter}
            onChange={(e) => {
              setVerifiedFilter(e.target.value);
              setPage(1);
            }}
            aria-label="Filter by coach verification status"
            className="bg-surface-subtle/60 border border-line rounded-lg px-2.5 py-1.5 text-xs text-ink-primary outline-none focus:border-brand"
          >
            <option value="">All Verification Statuses</option>
            <option value="PENDING">Pending Verification</option>
            <option value="VERIFIED">Verified Coaches</option>
            <option value="REJECTED">Rejected Coaches</option>
          </select>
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
          data={coaches}
          keyExtractor={(c) => c.id}
          loading={loading}
          isRefreshing={isRefreshing}
          emptyTitle="No coaches found"
          emptyDescription="Try selecting a different verification filter or add a new coach."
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

      <Modal isOpen={isAddModalOpen} onClose={() => setIsAddModalOpen(false)} title="Add New Coach" maxWidth="lg">
        <form onSubmit={handleCreateCoach} className="space-y-3.5 text-xs">
          {formError && (
            <div className="p-2.5 bg-rose-500/10 border border-rose-500/20 rounded-lg text-rose-600 dark:text-rose-400">
              {formError}
            </div>
          )}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Full Name *</label>
              <input
                type="text"
                required
                value={newCoach.name}
                onChange={(e) => setNewCoach({ ...newCoach, name: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Email</label>
              <input
                type="email"
                value={newCoach.email}
                onChange={(e) => setNewCoach({ ...newCoach, email: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Phone</label>
              <input
                type="text"
                value={newCoach.phone}
                onChange={(e) => setNewCoach({ ...newCoach, phone: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Sport</label>
              <select
                value={newCoach.sportId}
                onChange={(e) => setNewCoach({ ...newCoach, sportId: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              >
                <option value="">General</option>
                {sports.map((s) => (
                  <option key={s.id} value={s.id}>{s.name}</option>
                ))}
              </select>
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Specialization *</label>
              <input
                type="text"
                required
                value={newCoach.specialization}
                onChange={(e) => setNewCoach({ ...newCoach, specialization: e.target.value })}
                placeholder="e.g. Fast Bowling, Batting"
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Coaching Mode</label>
              <select
                value={newCoach.mode}
                onChange={(e) => {
                  const mode = e.target.value as 'ONLINE' | 'OFFLINE' | 'BOTH';
                  setNewCoach({
                    ...newCoach,
                    mode,
                    onlineEnabled: mode === 'ONLINE' || mode === 'BOTH',
                    offlineEnabled: mode === 'OFFLINE' || mode === 'BOTH',
                  });
                }}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              >
                <option value="BOTH">Online &amp; Offline</option>
                <option value="ONLINE">Online Only</option>
                <option value="OFFLINE">Offline Only</option>
              </select>
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Experience (Years)</label>
              <input
                type="number"
                min="0"
                value={newCoach.experienceYears}
                onChange={(e) => setNewCoach({ ...newCoach, experienceYears: Number(e.target.value) || 0 })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Hourly Rate (₹)</label>
              <input
                type="number"
                min="0"
                value={newCoach.hourlyRate}
                onChange={(e) => setNewCoach({ ...newCoach, hourlyRate: Number(e.target.value) || 0 })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">City</label>
              <input
                type="text"
                value={newCoach.city}
                onChange={(e) => setNewCoach({ ...newCoach, city: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">State</label>
              <input
                type="text"
                value={newCoach.state}
                onChange={(e) => setNewCoach({ ...newCoach, state: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Qualification</label>
              <input
                type="text"
                value={newCoach.qualification}
                onChange={(e) => setNewCoach({ ...newCoach, qualification: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Verification Status</label>
              <select
                value={newCoach.verificationStatus}
                onChange={(e) => setNewCoach({ ...newCoach, verificationStatus: e.target.value as any })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              >
                <option value="VERIFIED">Verified</option>
                <option value="PENDING">Pending</option>
                <option value="REJECTED">Rejected</option>
              </select>
            </div>
          </div>
          <div>
            <label className="block text-ink-secondary font-medium mb-1">Bio</label>
            <textarea
              rows={2}
              value={newCoach.bio}
              onChange={(e) => setNewCoach({ ...newCoach, bio: e.target.value })}
              className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
            />
          </div>
          <div className="flex justify-end gap-2 pt-3 border-t border-line">
            <Button variant="outline" type="button" onClick={() => setIsAddModalOpen(false)}>Cancel</Button>
            <Button type="submit" isLoading={submitting}>Create Coach</Button>
          </div>
        </form>
      </Modal>
    </div>
  );
};
