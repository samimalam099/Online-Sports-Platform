import React, { Suspense, lazy, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { academiesService } from '../../services/academies.service';
import { Academy } from '../../types/academy';
import { useToast } from '../../context/ToastContext';
import { useStaleSafeFetch } from '../../hooks/useStaleSafeFetch';
import { PageHeader } from '../../components/common/PageHeader';
import { FilterToolbar } from '../../components/common/FilterToolbar';
import { DataTable, DataTableColumn } from '../../components/common/DataTable';
import { StatusBadge } from '../../components/common/StatusBadge';
import { Pagination } from '../../components/common/Pagination';
import { DetailDrawer } from '../../components/common/DetailDrawer';
import { Card } from '../../components/common/Card';
import { Button } from '../../components/common/Button';
import { Modal } from '../../components/common/Modal';
import { Skeleton } from '../../components/common/Skeleton';
import type { LocationMapItem } from '../../components/common/LocationMap';
import { formatDate } from '../../utils/formatters';
import { CheckCircle, XCircle, Eye, Map, Phone, Mail, User, Trash2, Plus, RefreshCw } from 'lucide-react';

const LazyLocationMap = lazy(() =>
  import('../../components/common/LocationMap').then((m) => ({ default: m.LocationMap })),
);

export const AcademiesListPage: React.FC = () => {
  const { toast, confirm } = useToast();
  const [searchParams] = useSearchParams();
  const [verifiedFilter, setVerifiedFilter] = useState(searchParams.get('verified') || '');
  const [page, setPage] = useState(1);
  const [showMap, setShowMap] = useState(false);
  const [selectedAcademy, setSelectedAcademy] = useState<Academy | null>(null);
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [newAcademy, setNewAcademy] = useState({
    academyName: '',
    city: 'Mumbai',
    state: 'Maharashtra',
    address: '',
    description: '',
  });
  const [submittingAcademy, setSubmittingAcademy] = useState(false);
  const limit = 15;

  const { data, loading, isRefreshing, error, refresh } = useStaleSafeFetch<{
    items: Academy[];
    meta: { page: number; limit: number; total: number; totalPages: number };
  }>(
    async () => {
      const res = await academiesService.getAcademies({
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

  const academies = data?.items || [];
  const meta = data?.meta || { page, limit, total: 0, totalPages: 1 };

  const handleCreateAcademy = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmittingAcademy(true);
    try {
      await academiesService.createAcademy(newAcademy);
      toast.success('Academy created successfully.');
      setIsAddModalOpen(false);
      setNewAcademy({ academyName: '', city: 'Mumbai', state: 'Maharashtra', address: '', description: '' });
      refresh();
    } catch (err: any) {
      toast.error(err.response?.data?.message || 'Failed to create academy.');
    } finally {
      setSubmittingAcademy(false);
    }
  };

  const handleVerify = async (id: string, status: 'APPROVED' | 'REJECTED') => {
    try {
      await academiesService.updateVerification(id, status);
      toast.success(`Academy ${status.toLowerCase()}.`);
      refresh();
    } catch {
      toast.error('Failed to update academy verification.');
    }
  };

  const handleDeleteAcademy = async (academy: Academy) => {
    const ok = await confirm({
      title: 'Delete Academy',
      message: `Are you sure you want to permanently delete "${academy.academyName}"? This action cannot be undone.`,
      confirmText: 'Delete Academy',
      confirmVariant: 'danger',
    });
    if (!ok) return;

    try {
      await academiesService.deleteAcademy(academy.id);
      toast.success(`"${academy.academyName}" deleted.`);
      if (selectedAcademy?.id === academy.id) setSelectedAcademy(null);
      refresh();
    } catch {
      toast.error('Failed to delete academy.');
    }
  };

  const mapItems: LocationMapItem[] = academies
    .filter((a) => a.latitude != null && a.longitude != null)
    .map((a) => ({
      id: a.id,
      name: a.academyName,
      latitude: a.latitude!,
      longitude: a.longitude!,
      subtitle: `${a.city || 'Location'}, ${a.state || ''}`,
      category: a.verificationStatus,
    }));

  const columns: DataTableColumn<Academy>[] = [
    {
      key: 'name',
      header: 'Academy',
      render: (a) => <span className="font-medium text-ink-primary">{a.academyName}</span>,
    },
    {
      key: 'location',
      header: 'Location',
      render: (a) => <span className="text-ink-muted">{a.city || 'N/A'}, {a.state || 'N/A'}</span>,
    },
    {
      key: 'owner',
      header: 'Owner',
      render: (a) => <span className="text-ink-secondary">{a.owner?.name || 'Owner'}</span>,
    },
    {
      key: 'status',
      header: 'Verification',
      render: (a) => <StatusBadge status={a.verificationStatus} />,
    },
    {
      key: 'actions',
      header: 'Actions',
      align: 'right',
      render: (a) => (
        <div className="flex items-center justify-end gap-1.5" onClick={(e) => e.stopPropagation()}>
          <Button variant="ghost" size="sm" onClick={() => setSelectedAcademy(a)} title="View Details">
            <Eye className="w-3.5 h-3.5" />
          </Button>
          {a.verificationStatus !== 'VERIFIED' && (
            <Button
              variant="outline"
              size="sm"
              onClick={() => handleVerify(a.id, 'APPROVED')}
              className="gap-1 text-brand border-brand/30 hover:bg-brand-soft"
            >
              <CheckCircle className="w-3 h-3" /> Approve
            </Button>
          )}
          {a.verificationStatus !== 'REJECTED' && (
            <Button
              variant="outline"
              size="sm"
              onClick={() => handleVerify(a.id, 'REJECTED')}
              className="gap-1 text-rose-600 dark:text-rose-400 border-rose-500/30 hover:bg-rose-500/10"
            >
              <XCircle className="w-3 h-3" /> Reject
            </Button>
          )}
          <button
            type="button"
            onClick={() => handleDeleteAcademy(a)}
            title="Delete Academy"
            aria-label={`Delete ${a.academyName}`}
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
        title="Academies"
        subtitle="Review, approve, or reject sports academy verification requests."
        actions={
          <>
            <Button
              variant={showMap ? 'primary' : 'outline'}
              size="sm"
              onClick={() => setShowMap((v) => !v)}
              className="gap-1.5"
            >
              <Map className="w-3.5 h-3.5" />
              {showMap ? 'Hide Map' : 'Map View'}
            </Button>
            <Button variant="secondary" size="sm" onClick={refresh} disabled={isRefreshing} className="gap-1.5">
              <RefreshCw className={`w-3.5 h-3.5 ${isRefreshing ? 'animate-spin' : ''}`} />
              Refresh
            </Button>
            <Button size="sm" onClick={() => setIsAddModalOpen(true)} className="gap-1.5">
              <Plus className="w-3.5 h-3.5" /> Add Academy
            </Button>
          </>
        }
      />

      {showMap && (
        <Card title="Academy Locations">
          <Suspense fallback={<Skeleton className="h-[340px] w-full rounded-lg" />}>
            <LazyLocationMap items={mapItems} height="340px" />
          </Suspense>
        </Card>
      )}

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
            aria-label="Filter by verification status"
            className="bg-surface-subtle/60 border border-line rounded-lg px-2.5 py-1.5 text-xs text-ink-primary outline-none focus:border-brand"
          >
            <option value="">All Verification Statuses</option>
            <option value="false">Pending Verification</option>
            <option value="true">Verified Academies</option>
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
          data={academies}
          keyExtractor={(a) => a.id}
          loading={loading}
          isRefreshing={isRefreshing}
          emptyTitle="No academies found"
          emptyDescription="Try selecting a different verification filter."
          onRowClick={setSelectedAcademy}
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

      <DetailDrawer
        isOpen={!!selectedAcademy}
        onClose={() => setSelectedAcademy(null)}
        title={selectedAcademy?.academyName || 'Academy Details'}
        subtitle={selectedAcademy ? `${selectedAcademy.city || ''}, ${selectedAcademy.state || ''}` : undefined}
        footer={
          selectedAcademy && (
            <>
              {selectedAcademy.verificationStatus !== 'VERIFIED' && (
                <Button
                  size="sm"
                  onClick={() => {
                    handleVerify(selectedAcademy.id, 'APPROVED');
                    setSelectedAcademy(null);
                  }}
                >
                  Approve Academy
                </Button>
              )}
              <Button variant="outline" size="sm" onClick={() => setSelectedAcademy(null)}>
                Close
              </Button>
            </>
          )
        }
      >
        {selectedAcademy && (
          <div className="space-y-4 text-xs">
            <div className="flex items-center justify-between">
              <span className="text-ink-muted">Verification Status</span>
              <StatusBadge status={selectedAcademy.verificationStatus} />
            </div>
            <div className="p-3 rounded-lg bg-surface-subtle/60 border border-line space-y-2">
              <div className="text-ink-muted font-medium uppercase text-[10px]">Address &amp; Info</div>
              <p className="text-ink-primary">{selectedAcademy.address || 'No street address provided.'}</p>
              <p className="text-ink-muted">{selectedAcademy.description || 'No description provided.'}</p>
              <p className="text-[11px] text-ink-muted">Created {formatDate(selectedAcademy.createdAt)}</p>
            </div>
            {selectedAcademy.owner && (
              <div className="p-3 rounded-lg bg-surface-subtle/60 border border-line space-y-1.5">
                <div className="text-ink-muted font-medium uppercase text-[10px]">Owner</div>
                <div className="flex items-center gap-2 text-ink-primary font-medium">
                  <User className="w-3.5 h-3.5 text-ink-muted" />
                  <Link to={`/users/${selectedAcademy.owner.id}`} className="hover:underline text-brand">
                    {selectedAcademy.owner.name}
                  </Link>
                </div>
                {selectedAcademy.owner.email && (
                  <div className="flex items-center gap-2 text-ink-muted">
                    <Mail className="w-3.5 h-3.5" /> {selectedAcademy.owner.email}
                  </div>
                )}
                {selectedAcademy.owner.mobile && (
                  <div className="flex items-center gap-2 text-ink-muted">
                    <Phone className="w-3.5 h-3.5" /> {selectedAcademy.owner.mobile}
                  </div>
                )}
              </div>
            )}
          </div>
        )}
      </DetailDrawer>

      <Modal isOpen={isAddModalOpen} onClose={() => setIsAddModalOpen(false)} title="Add New Academy">
        <form onSubmit={handleCreateAcademy} className="space-y-3.5 text-xs">
          <div>
            <label className="block text-ink-secondary font-medium mb-1">Academy Name *</label>
            <input
              type="text"
              required
              value={newAcademy.academyName}
              onChange={(e) => setNewAcademy({ ...newAcademy, academyName: e.target.value })}
              className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
            />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className="block text-ink-secondary font-medium mb-1">City *</label>
              <input
                type="text"
                required
                value={newAcademy.city}
                onChange={(e) => setNewAcademy({ ...newAcademy, city: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">State *</label>
              <input
                type="text"
                required
                value={newAcademy.state}
                onChange={(e) => setNewAcademy({ ...newAcademy, state: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
          </div>
          <div>
            <label className="block text-ink-secondary font-medium mb-1">Address</label>
            <input
              type="text"
              value={newAcademy.address}
              onChange={(e) => setNewAcademy({ ...newAcademy, address: e.target.value })}
              className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
            />
          </div>
          <div>
            <label className="block text-ink-secondary font-medium mb-1">Description</label>
            <textarea
              rows={3}
              value={newAcademy.description}
              onChange={(e) => setNewAcademy({ ...newAcademy, description: e.target.value })}
              className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2 text-ink-primary outline-none focus:border-brand"
            />
          </div>
          <div className="flex justify-end gap-2 pt-3 border-t border-line">
            <Button variant="outline" type="button" onClick={() => setIsAddModalOpen(false)}>Cancel</Button>
            <Button type="submit" isLoading={submittingAcademy}>Create Academy</Button>
          </div>
        </form>
      </Modal>
    </div>
  );
};
