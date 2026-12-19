import React, { Suspense, lazy, useEffect, useState } from 'react';
import { groundsService } from '../../services/grounds.service';
import { AdminGround } from '../../api/grounds.api';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { Skeleton, TableSkeleton } from '../../components/common/Skeleton';
import { EmptyState } from '../../components/common/EmptyState';
import type { LocationMapItem } from '../../components/common/LocationMap';

const LazyLocationMap = lazy(() =>
  import('../../components/common/LocationMap').then((m) => ({ default: m.LocationMap })),
);
import { Modal } from '../../components/common/Modal';
import { ConfirmModal } from '../../components/common/ConfirmModal';
import { adminService } from '../../services/admin.service';
import { User } from '../../types/user';
import { useToast } from '../../context/ToastContext';
import {
  CheckCircle,
  XCircle,
  MapPin,
  Map,
  Eye,
  Search,
  RefreshCw,
  Phone,
  Mail,
  Clock,
  IndianRupee,
  Layers,
  Trash2,
  Plus,
} from 'lucide-react';

export const GroundsListPage: React.FC = () => {
  const { confirm } = useToast();
  const [grounds, setGrounds] = useState<AdminGround[]>([]);
  const [filteredGrounds, setFilteredGrounds] = useState<AdminGround[]>([]);
  const [statusFilter, setStatusFilter] = useState<string>('ALL');
  const [searchQuery, setSearchQuery] = useState<string>('');
  const [loading, setLoading] = useState<boolean>(true);
  const [actionLoadingId, setActionLoadingId] = useState<string | null>(null);
  const [showMap, setShowMap] = useState<boolean>(false);
  const [selectedGround, setSelectedGround] = useState<AdminGround | null>(null);
  const [rejectionGroundId, setRejectionGroundId] = useState<string | null>(null);
  const [rejectionReason, setRejectionReason] = useState<string>('');
  const [alertMessage, setAlertMessage] = useState<{ text: string; type: 'success' | 'error' } | null>(null);
  const [targetDeleteGround, setTargetDeleteGround] = useState<AdminGround | null>(null);
  const [deleteConfirmOpen, setDeleteConfirmOpen] = useState(false);
  const [deleteLoading, setDeleteLoading] = useState(false);

  // Add Modal state
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [newGround, setNewGround] = useState({
    name: '',
    city: '',
    state: '',
    address: '',
    pricePerHour: '',
    ownershipMode: 'PLATFORM' as 'PLATFORM' | 'PARTNER',
    ownerId: '',
  });
  const [groundOwners, setGroundOwners] = useState<User[]>([]);
  const [submittingGround, setSubmittingGround] = useState(false);

  const handleCreateGround = async (e: React.FormEvent) => {
    e.preventDefault();
    if (newGround.ownershipMode === 'PARTNER' && !newGround.ownerId) {
      showAlert('Select a ground owner for partner-owned venues.', 'error');
      return;
    }
    if (!newGround.city.trim() || !newGround.state.trim() || newGround.pricePerHour === '' || !Number.isFinite(Number(newGround.pricePerHour)) || Number(newGround.pricePerHour) < 0) {
      showAlert('Enter a city, state, and valid hourly price for this ground.', 'error');
      return;
    }
    setSubmittingGround(true);
    try {
      await groundsService.createGround({
        name: newGround.name,
        city: newGround.city,
        state: newGround.state,
        address: newGround.address,
        pricePerHour: Number(newGround.pricePerHour),
        ownerId: newGround.ownershipMode === 'PARTNER' ? newGround.ownerId : undefined,
      });
      setIsAddModalOpen(false);
      setNewGround({
        name: '',
        city: '',
        state: '',
        address: '',
        pricePerHour: '',
        ownershipMode: 'PLATFORM',
        ownerId: '',
      });
      fetchGrounds();
      showAlert('Ground created successfully!', 'success');
    } catch (err) {
      showAlert('Failed to create ground.', 'error');
    } finally {
      setSubmittingGround(false);
    }
  };

  const openAddGroundModal = async () => {
    setIsAddModalOpen(true);
    try {
      const result = await adminService.getUsers({
        role: 'GROUND_OWNER',
        isActive: true,
        page: 1,
        limit: 100,
      });
      setGroundOwners(result.data);
    } catch (err) {
      console.error('Failed to load ground owners:', err);
      showAlert('Unable to load ground owners. Platform-owned grounds can still be created.', 'error');
    }
  };

  const fetchGrounds = async () => {
    setLoading(true);
    try {
      const data = await groundsService.getVerificationRequests();
      setGrounds(data);
    } catch (err) {
      console.error('Failed to fetch grounds:', err);
      showAlert('Failed to load grounds. Ensure backend is running.', 'error');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchGrounds();
  }, []);

  useEffect(() => {
    let result = [...grounds];

    if (statusFilter !== 'ALL') {
      result = result.filter((g) => g.verificationStatus === statusFilter);
    }

    if (searchQuery.trim()) {
      const q = searchQuery.toLowerCase();
      result = result.filter(
        (g) =>
          g.name?.toLowerCase().includes(q) ||
          g.city?.toLowerCase().includes(q) ||
          g.state?.toLowerCase().includes(q) ||
          g.address?.toLowerCase().includes(q) ||
          g.owner?.name?.toLowerCase().includes(q) ||
          g.owner?.mobile?.includes(q) ||
          g.sports?.some((s) => s.toLowerCase().includes(q))
      );
    }

    setFilteredGrounds(result);
  }, [grounds, statusFilter, searchQuery]);

  const showAlert = (text: string, type: 'success' | 'error') => {
    setAlertMessage({ text, type });
    setTimeout(() => setAlertMessage(null), 4000);
  };

  const handleApprove = async (ground: AdminGround) => {
    const ok = await confirm({
      title: 'Approve Ground',
      message: `Approve and verify "${ground.name}"? It will become active and visible to all players.`,
      confirmText: 'Approve Ground',
      confirmVariant: 'primary',
    });
    if (!ok) {
      return;
    }
    setActionLoadingId(ground.id);
    try {
      await groundsService.verifyGround(ground.id);
      showAlert(`✅ "${ground.name}" approved successfully! It is now live on the app.`, 'success');
      await fetchGrounds();
      if (selectedGround?.id === ground.id) {
        setSelectedGround(null);
      }
    } catch (err) {
      console.error(err);
      showAlert(`Failed to approve "${ground.name}".`, 'error');
    } finally {
      setActionLoadingId(null);
    }
  };

  const handleRejectSubmit = async () => {
    if (!rejectionGroundId) return;
    setActionLoadingId(rejectionGroundId);
    try {
      await groundsService.rejectGround(rejectionGroundId, rejectionReason.trim() || undefined);
      showAlert('Ground rejected and owner notified.', 'success');
      setRejectionGroundId(null);
      setRejectionReason('');
      await fetchGrounds();
      if (selectedGround?.id === rejectionGroundId) {
        setSelectedGround(null);
      }
    } catch (err) {
      console.error(err);
      showAlert('Failed to reject ground.', 'error');
    } finally {
      setActionLoadingId(null);
    }
  };

  const handleDeleteGround = async () => {
    if (!targetDeleteGround) return;
    setDeleteLoading(true);
    try {
      await groundsService.deleteGround(targetDeleteGround.id);
      showAlert(`Ground "${targetDeleteGround.name}" deleted successfully.`, 'success');
      setDeleteConfirmOpen(false);
      setTargetDeleteGround(null);
      await fetchGrounds();
    } catch (err) {
      console.error('Failed to delete ground:', err);
      showAlert('Failed to delete ground.', 'error');
    } finally {
      setDeleteLoading(false);
    }
  };

  const counts = {
    all: grounds.length,
    pending: grounds.filter((g) => g.verificationStatus === 'PENDING_VERIFICATION').length,
    verified: grounds.filter((g) => g.verificationStatus === 'VERIFIED').length,
    rejected: grounds.filter((g) => g.verificationStatus === 'REJECTED').length,
  };

  const mapItems: LocationMapItem[] = filteredGrounds
    .filter((g) => g.latitude && g.longitude)
    .map((g) => ({
      id: g.id,
      name: g.name,
      latitude: g.latitude!,
      longitude: g.longitude!,
      subtitle: `${g.city || 'India'} • ₹${g.pricePerHour || 500}/hr`,
      category: g.verificationStatus,
    }));

  return (
    <div className="space-y-6">
      {/* Header & Controls */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-ink-primary flex items-center gap-2">
            Grounds & Turfs Moderation
            <span className="text-xs font-normal px-2.5 py-0.5 rounded-full bg-emerald-500/20 text-brand border border-emerald-500/30">
              Live Approvals
            </span>
          </h2>
          <p className="text-xs text-ink-muted mt-1">
            Review user-submitted sports grounds, approve verification to make them live on the app, or reject.
          </p>
        </div>

        <div className="flex items-center gap-2 flex-wrap">
          <Button size="sm" onClick={openAddGroundModal}>
            <Plus className="w-3.5 h-3.5 mr-1.5" />
            Add New Ground
          </Button>
          <Button variant="outline" size="sm" onClick={fetchGrounds} disabled={loading}>
            <RefreshCw className={`w-3.5 h-3.5 mr-1.5 ${loading ? 'animate-spin' : ''}`} />
            Refresh
          </Button>
          <Button
            variant={showMap ? 'primary' : 'outline'}
            size="sm"
            onClick={() => setShowMap(!showMap)}
          >
            <Map className="w-3.5 h-3.5 mr-1.5" />
            {showMap ? 'Hide Map' : 'OpenStreetMap'}
          </Button>
        </div>
      </div>

      {/* Alert Notification */}
      {alertMessage && (
        <div
          className={`p-3.5 rounded-xl border text-sm font-medium transition-all ${
            alertMessage.type === 'success'
              ? 'bg-emerald-950/40 border-emerald-800 text-emerald-300'
              : 'bg-rose-950/40 border-rose-800 text-rose-300'
          }`}
        >
          {alertMessage.text}
        </div>
      )}

      {/* Stat Cards */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
        <button
          onClick={() => setStatusFilter('ALL')}
          className={`text-left p-3.5 rounded-xl border transition-all ${
            statusFilter === 'ALL'
              ? 'bg-surface border-indigo-500/80 ring-1 ring-indigo-500/50'
              : 'bg-surface-subtle/60 border-line hover:border-line-strong'
          }`}
        >
          <p className="text-xs text-ink-muted font-medium">All Grounds</p>
          <p className="text-xl font-bold text-ink-primary mt-1">{counts.all}</p>
        </button>

        <button
          onClick={() => setStatusFilter('PENDING_VERIFICATION')}
          className={`text-left p-3.5 rounded-xl border transition-all ${
            statusFilter === 'PENDING_VERIFICATION'
              ? 'bg-amber-950/30 border-amber-500/80 ring-1 ring-amber-500/50'
              : 'bg-surface-subtle/60 border-line hover:border-line-strong'
          }`}
        >
          <div className="flex items-center justify-between">
            <p className="text-xs text-amber-600 font-medium">Pending Approval</p>
            {counts.pending > 0 && (
              <span className="w-2 h-2 rounded-full bg-amber-400 animate-pulse"></span>
            )}
          </div>
          <p className="text-xl font-bold text-amber-600 mt-1">{counts.pending}</p>
        </button>

        <button
          onClick={() => setStatusFilter('VERIFIED')}
          className={`text-left p-3.5 rounded-xl border transition-all ${
            statusFilter === 'VERIFIED'
              ? 'bg-emerald-950/30 border-emerald-500/80 ring-1 ring-emerald-500/50'
              : 'bg-surface-subtle/60 border-line hover:border-line-strong'
          }`}
        >
          <p className="text-xs text-brand font-medium">Live & Verified</p>
          <p className="text-xl font-bold text-brand mt-1">{counts.verified}</p>
        </button>

        <button
          onClick={() => setStatusFilter('REJECTED')}
          className={`text-left p-3.5 rounded-xl border transition-all ${
            statusFilter === 'REJECTED'
              ? 'bg-rose-950/30 border-rose-500/80 ring-1 ring-rose-500/50'
              : 'bg-surface-subtle/60 border-line hover:border-line-strong'
          }`}
        >
          <p className="text-xs text-rose-600 font-medium">Rejected</p>
          <p className="text-xl font-bold text-rose-600 mt-1">{counts.rejected}</p>
        </button>
      </div>

      {/* Map View */}
      {showMap && (
        <Card title="Ground Locations (OpenStreetMap)">
          <Suspense fallback={<Skeleton className="h-[360px] w-full rounded-lg" />}>
            <LazyLocationMap items={mapItems} height="360px" />
          </Suspense>
        </Card>
      )}

      {/* Search & Filters */}
      <div className="flex flex-col sm:flex-row items-center gap-3">
        <div className="relative flex-1 w-full">
          <Search className="w-4 h-4 text-ink-muted absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            placeholder="Search grounds by name, city, owner phone, sport..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="w-full bg-surface-subtle/60 border border-line rounded-xl pl-9 pr-4 py-2 text-xs text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-indigo-500"
          />
        </div>

        <select
          value={statusFilter}
          onChange={(e) => setStatusFilter(e.target.value)}
          className="bg-surface-subtle/60 border border-line rounded-xl px-3 py-2 text-xs text-ink-primary focus:outline-none focus:border-indigo-500"
        >
          <option value="ALL">All Statuses ({counts.all})</option>
          <option value="PENDING_VERIFICATION">Pending Approval ({counts.pending})</option>
          <option value="VERIFIED">Verified & Live ({counts.verified})</option>
          <option value="REJECTED">Rejected ({counts.rejected})</option>
        </select>
      </div>

      {/* Grounds Table / List */}
      <Card title={`Ground Registrations (${filteredGrounds.length})`}>
        {loading ? (
          <TableSkeleton />
        ) : filteredGrounds.length === 0 ? (
          <EmptyState
            title="No grounds found"
            description={
              statusFilter !== 'ALL'
                ? `No grounds match the "${statusFilter}" status filter.`
                : 'No registered grounds yet.'
            }
          />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs text-ink-secondary">
              <thead className="bg-surface/60 border-b border-line text-ink-muted font-medium">
                <tr>
                  <th className="py-3 px-3">Ground / Turf</th>
                  <th className="py-3 px-3">Location</th>
                  <th className="py-3 px-3">Sports & Type</th>
                  <th className="py-3 px-3">Pricing</th>
                  <th className="py-3 px-3">Owner Contact</th>
                  <th className="py-3 px-3">Verification</th>
                  <th className="py-3 px-3 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-line">
                {filteredGrounds.map((g) => {
                  const isPending = g.verificationStatus === 'PENDING_VERIFICATION';
                  const isVerified = g.verificationStatus === 'VERIFIED';
                  const isRejected = g.verificationStatus === 'REJECTED';
                  const isProcessing = actionLoadingId === g.id;

                  return (
                    <tr key={g.id} className="hover:bg-surface/40 transition-colors">
                      <td className="py-3.5 px-3">
                        <div className="flex items-center gap-3">
                          {g.images && g.images.length > 0 ? (
                            <img
                              src={g.images[0]}
                              alt={g.name}
                              className="w-10 h-10 rounded-lg object-cover bg-surface-subtle flex-shrink-0"
                            />
                          ) : (
                            <div className="w-10 h-10 rounded-lg bg-emerald-500/10 text-brand flex items-center justify-center font-bold flex-shrink-0">
                              🏟️
                            </div>
                          )}
                          <div>
                            <p className="font-semibold text-ink-primary">{g.name}</p>
                            <span className="text-[10px] text-ink-muted">
                              {g.groundType || 'OUTDOOR'}
                            </span>
                          </div>
                        </div>
                      </td>

                      <td className="py-3.5 px-3">
                        <div className="flex items-center gap-1.5 text-ink-secondary">
                          <MapPin className="w-3.5 h-3.5 text-ink-muted flex-shrink-0" />
                          <span>
                            {g.city || 'N/A'}, {g.state || ''}
                          </span>
                        </div>
                        {g.address && (
                          <p className="text-[11px] text-ink-muted truncate max-w-[180px]">
                            {g.address}
                          </p>
                        )}
                      </td>

                      <td className="py-3.5 px-3">
                        <div className="flex flex-wrap gap-1 max-w-[150px]">
                          {g.sports && g.sports.length > 0 ? (
                            g.sports.slice(0, 2).map((s) => (
                              <span
                                key={s}
                                className="px-1.5 py-0.5 rounded bg-surface-subtle text-[10px] text-ink-secondary font-medium"
                              >
                                {s}
                              </span>
                            ))
                          ) : (
                            <span className="text-ink-muted text-[11px]">Cricket, Football</span>
                          )}
                          {g.sports && g.sports.length > 2 && (
                            <span className="text-[10px] text-ink-muted">
                              +{g.sports.length - 2}
                            </span>
                          )}
                        </div>
                      </td>

                      <td className="py-3.5 px-3">
                        <span className="font-bold text-ink-primary">
                          ₹{g.pricePerHour || 500}
                        </span>
                        <span className="text-[10px] text-ink-muted">/hr</span>
                      </td>

                      <td className="py-3.5 px-3">
                        <p className="font-medium text-ink-primary">
                          {g.owner?.name || g.contactPhone || 'Self Registered'}
                        </p>
                        <p className="text-[11px] text-ink-muted">
                          {g.owner?.mobile || g.contactPhone || '—'}
                        </p>
                      </td>

                      <td className="py-3.5 px-3">
                        <Badge
                          variant={
                            isVerified
                              ? 'success'
                              : isRejected
                              ? 'danger'
                              : 'warning'
                          }
                        >
                          {isPending
                            ? 'PENDING APPROVAL'
                            : isVerified
                            ? 'LIVE & VERIFIED'
                            : isRejected
                            ? 'REJECTED'
                            : g.verificationStatus}
                        </Badge>
                      </td>

                      <td className="py-3.5 px-3 text-right">
                        <div className="flex items-center justify-end gap-1.5">
                          <Button
                            variant="ghost"
                            size="sm"
                            onClick={() => setSelectedGround(g)}
                            title="View Details"
                          >
                            <Eye className="w-3.5 h-3.5 text-ink-muted hover:text-ink-primary" />
                          </Button>

                          {isPending && (
                            <>
                              <Button
                                variant="primary"
                                size="sm"
                                disabled={isProcessing}
                                onClick={() => handleApprove(g)}
                                className="bg-brand hover:bg-emerald-500 text-white"
                              >
                                <CheckCircle className="w-3.5 h-3.5 mr-1" />
                                Approve
                              </Button>

                              <Button
                                variant="danger"
                                size="sm"
                                disabled={isProcessing}
                                onClick={() => {
                                  setRejectionGroundId(g.id);
                                  setRejectionReason('');
                                }}
                              >
                                <XCircle className="w-3.5 h-3.5 mr-1" />
                                Reject
                              </Button>
                            </>
                          )}

                          {isRejected && (
                            <Button
                              variant="outline"
                              size="sm"
                              disabled={isProcessing}
                              onClick={() => handleApprove(g)}
                              className="text-brand border-emerald-500/30 hover:bg-emerald-500/10"
                            >
                              <CheckCircle className="w-3.5 h-3.5 mr-1" />
                              Re-approve
                            </Button>
                          )}

                          <Button
                            variant="danger"
                            size="sm"
                            disabled={isProcessing}
                            title="Delete Ground Permanently"
                            onClick={() => {
                              setTargetDeleteGround(g);
                              setDeleteConfirmOpen(true);
                            }}
                          >
                            <Trash2 className="w-3.5 h-3.5 mr-1" />
                            Delete
                          </Button>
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

      {/* Ground Details Modal */}
      {selectedGround && (
        <Modal
          isOpen={!!selectedGround}
          onClose={() => setSelectedGround(null)}
          title={selectedGround.name}
        >
          <div className="space-y-4 text-xs">
            {/* Image Preview */}
            {selectedGround.images && selectedGround.images.length > 0 && (
              <div className="grid grid-cols-2 gap-2">
                {selectedGround.images.slice(0, 2).map((img, i) => (
                  <img
                    key={i}
                    src={img}
                    alt={selectedGround.name}
                    className="w-full h-32 object-cover rounded-lg border border-line"
                  />
                ))}
              </div>
            )}

            <div className="grid grid-cols-2 gap-3 bg-surface/60 p-3 rounded-xl border border-line">
              <div>
                <span className="text-ink-muted">Ground Type:</span>
                <p className="font-semibold text-ink-primary">{selectedGround.groundType || 'OUTDOOR'}</p>
              </div>
              <div>
                <span className="text-ink-muted">Status:</span>
                <div>
                  <Badge
                    variant={
                      selectedGround.verificationStatus === 'VERIFIED'
                        ? 'success'
                        : selectedGround.verificationStatus === 'REJECTED'
                        ? 'danger'
                        : 'warning'
                    }
                  >
                    {selectedGround.verificationStatus}
                  </Badge>
                </div>
              </div>
              <div>
                <span className="text-ink-muted">Base Price:</span>
                <p className="font-semibold text-brand">₹{selectedGround.pricePerHour || 500}/hr</p>
              </div>
              <div>
                <span className="text-ink-muted">Weekend / Peak:</span>
                <p className="font-semibold text-ink-primary">
                  ₹{selectedGround.weekendPrice || '—'} / ₹{selectedGround.peakHourPrice || '—'}
                </p>
              </div>
            </div>

            {/* Address */}
            <div className="bg-surface/60 p-3 rounded-xl border border-line">
              <span className="text-ink-muted">Full Address & Coordinates:</span>
              <p className="font-medium text-ink-primary mt-0.5">
                {selectedGround.address}, {selectedGround.city}, {selectedGround.state} - {selectedGround.country}
              </p>
              {selectedGround.latitude && selectedGround.longitude && (
                <p className="text-[11px] text-indigo-400 mt-1">
                  GPS: {selectedGround.latitude.toFixed(5)}, {selectedGround.longitude.toFixed(5)}
                </p>
              )}
            </div>

            {/* Timings & Contact */}
            <div className="grid grid-cols-2 gap-3 bg-surface/60 p-3 rounded-xl border border-line">
              <div>
                <span className="text-ink-muted">Operating Hours:</span>
                <p className="font-medium text-ink-primary">
                  {selectedGround.openingTime || '06:00'} - {selectedGround.closingTime || '23:00'}
                </p>
              </div>
              <div>
                <span className="text-ink-muted">Contact:</span>
                <p className="font-medium text-ink-primary">
                  {selectedGround.contactPhone || selectedGround.owner?.mobile || 'N/A'}
                </p>
              </div>
            </div>

            {/* Facilities */}
            {selectedGround.facilities && selectedGround.facilities.length > 0 && (
              <div>
                <span className="text-ink-muted font-medium">Facilities & Amenities:</span>
                <div className="flex flex-wrap gap-1.5 mt-1.5">
                  {selectedGround.facilities.map((fac) => (
                    <span
                      key={fac}
                      className="px-2 py-0.5 rounded-full bg-surface-subtle border border-line-strong text-ink-secondary text-[11px]"
                    >
                      ✓ {fac}
                    </span>
                  ))}
                </div>
              </div>
            )}

            {/* Modal Actions */}
            <div className="flex justify-end gap-2 pt-2 border-t border-line">
              {selectedGround.verificationStatus === 'PENDING_VERIFICATION' && (
                <>
                  <Button
                    variant="primary"
                    size="sm"
                    className="bg-brand hover:bg-emerald-500 text-white"
                    onClick={() => handleApprove(selectedGround)}
                  >
                    <CheckCircle className="w-3.5 h-3.5 mr-1" />
                    Approve Ground
                  </Button>
                  <Button
                    variant="danger"
                    size="sm"
                    onClick={() => {
                      setRejectionGroundId(selectedGround.id);
                      setRejectionReason('');
                    }}
                  >
                    <XCircle className="w-3.5 h-3.5 mr-1" />
                    Reject
                  </Button>
                </>
              )}
              <Button variant="outline" size="sm" onClick={() => setSelectedGround(null)}>
                Close
              </Button>
            </div>
          </div>
        </Modal>
      )}

      {/* Reject Modal */}
      {rejectionGroundId && (
        <Modal
          isOpen={!!rejectionGroundId}
          onClose={() => setRejectionGroundId(null)}
          title="Reject Ground Registration"
        >
          <div className="space-y-4 text-xs">
            <p className="text-ink-secondary">
              Please specify the reason for rejection. This reason will be displayed to the venue owner so they can fix issues and resubmit.
            </p>
            <textarea
              rows={3}
              value={rejectionReason}
              onChange={(e) => setRejectionReason(e.target.value)}
              placeholder="e.g., Incomplete address details, ground photo is unclear, invalid pricing structure..."
              className="w-full bg-surface-subtle/60 border border-line rounded-xl p-3 text-xs text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-rose-500"
            />
            <div className="flex justify-end gap-2">
              <Button variant="outline" size="sm" onClick={() => setRejectionGroundId(null)}>
                Cancel
              </Button>
              <Button
                variant="danger"
                size="sm"
                onClick={handleRejectSubmit}
                disabled={actionLoadingId === rejectionGroundId}
              >
                Confirm Rejection
              </Button>
            </div>
          </div>
        </Modal>
      )}

      {/* Delete Ground Confirm Modal */}
      <ConfirmModal
        isOpen={deleteConfirmOpen}
        onClose={() => setDeleteConfirmOpen(false)}
        onConfirm={handleDeleteGround}
        title="Delete Ground Permanently"
        message={`Are you sure you want to delete ground "${targetDeleteGround?.name}"? All slots, photos, and associated records will be permanently removed.`}
        confirmText="Delete Ground"
        confirmVariant="danger"
        isLoading={deleteLoading}
      />

      {/* Add Ground Modal */}
      <Modal isOpen={isAddModalOpen} onClose={() => setIsAddModalOpen(false)} title="Add New Sports Ground / Turf">
        <form onSubmit={handleCreateGround} className="space-y-4">
          <div>
            <label className="block text-xs text-ink-muted mb-1">Ground / Turf Name *</label>
            <input
              type="text"
              required
              value={newGround.name}
              onChange={(e) => setNewGround({ ...newGround, name: e.target.value })}
              placeholder="e.g. Royal Arena Sports Turf"
              className="w-full bg-surface-subtle/60 border border-line rounded-lg px-3 py-2 text-xs text-ink-primary"
            />
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
            <div>
              <label className="block text-xs text-ink-muted mb-1">City *</label>
              <input
                type="text"
                required
                value={newGround.city}
                onChange={(e) => setNewGround({ ...newGround, city: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg px-3 py-2 text-xs text-ink-primary"
              />
            </div>
            <div>
              <label className="block text-xs text-ink-muted mb-1">State *</label>
              <input
                type="text"
                required
                value={newGround.state}
                onChange={(e) => setNewGround({ ...newGround, state: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg px-3 py-2 text-xs text-ink-primary"
              />
            </div>
            <div>
              <label className="block text-xs text-ink-muted mb-1">Price per Hour (₹) *</label>
              <input
                type="number"
                required
                min="0"
                value={newGround.pricePerHour}
                onChange={(e) => setNewGround({ ...newGround, pricePerHour: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg px-3 py-2 text-xs text-ink-primary"
              />
            </div>
          </div>
          <div>
            <label className="block text-xs text-ink-muted mb-1">Ownership *</label>
            <select
              value={newGround.ownershipMode}
              onChange={(e) => setNewGround({
                ...newGround,
                ownershipMode: e.target.value as 'PLATFORM' | 'PARTNER',
                ownerId: '',
              })}
              className="w-full bg-surface-subtle/60 border border-line rounded-lg px-3 py-2 text-xs text-ink-primary"
            >
              <option value="PLATFORM">Platform-owned (Playxera)</option>
              <option value="PARTNER">Partner-owned</option>
            </select>
          </div>
          {newGround.ownershipMode === 'PARTNER' && (
            <div>
              <label className="block text-xs text-ink-muted mb-1">Ground Owner *</label>
              <select
                required
                value={newGround.ownerId}
                onChange={(e) => setNewGround({ ...newGround, ownerId: e.target.value })}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg px-3 py-2 text-xs text-ink-primary"
              >
                <option value="">Select a ground owner</option>
                {groundOwners.map((owner) => (
                  <option key={owner.id} value={owner.id}>{owner.name} — {owner.email}</option>
                ))}
              </select>
              {groundOwners.length === 0 && (
                <p className="mt-1 text-[11px] text-amber-600">No active ground-owner accounts found.</p>
              )}
            </div>
          )}
          <div>
            <label className="block text-xs text-ink-muted mb-1">Address</label>
            <input
              type="text"
              value={newGround.address}
              onChange={(e) => setNewGround({ ...newGround, address: e.target.value })}
              placeholder="e.g. 100 Ft Road, Indiranagar"
              className="w-full bg-surface-subtle/60 border border-line rounded-lg px-3 py-2 text-xs text-ink-primary"
            />
          </div>
          <div className="flex justify-end gap-2 pt-2">
            <Button variant="ghost" type="button" onClick={() => setIsAddModalOpen(false)}>
              Cancel
            </Button>
            <Button variant="primary" type="submit" disabled={submittingGround}>
              {submittingGround ? 'Creating...' : 'Register Ground'}
            </Button>
          </div>
        </form>
      </Modal>
    </div>
  );
};
