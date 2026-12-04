import React, { useEffect, useState } from 'react';
import { academiesService } from '../../services/academies.service';
import { Academy } from '../../types/academy';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { TableSkeleton } from '../../components/common/Skeleton';
import { EmptyState } from '../../components/common/EmptyState';
import { LocationMap, LocationMapItem } from '../../components/common/LocationMap';
import { Modal } from '../../components/common/Modal';
import { ConfirmModal } from '../../components/common/ConfirmModal';
import { CheckCircle, XCircle, Building2, MapPin, Eye, Map, Phone, Mail, User, Clock, Trash2, Plus } from 'lucide-react';
import { Link } from 'react-router-dom';

export const AcademiesListPage: React.FC = () => {
  const [academies, setAcademies] = useState<Academy[]>([]);
  const [meta, setMeta] = useState({ page: 1, limit: 10, total: 0, totalPages: 1 });
  const [verifiedFilter, setVerifiedFilter] = useState('');
  const [loading, setLoading] = useState(true);
  const [showMap, setShowMap] = useState(false);
  const [selectedAcademy, setSelectedAcademy] = useState<Academy | null>(null);
  const [targetDeleteAcademy, setTargetDeleteAcademy] = useState<Academy | null>(null);
  const [deleteConfirmOpen, setDeleteConfirmOpen] = useState(false);
  const [deleteLoading, setDeleteLoading] = useState(false);

  // Add Modal state
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [newAcademy, setNewAcademy] = useState({
    academyName: '',
    city: 'Mumbai',
    state: 'Maharashtra',
    address: '',
    description: '',
  });
  const [submittingAcademy, setSubmittingAcademy] = useState(false);

  const handleCreateAcademy = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmittingAcademy(true);
    try {
      await academiesService.createAcademy(newAcademy);
      setIsAddModalOpen(false);
      setNewAcademy({ academyName: '', city: 'Mumbai', state: 'Maharashtra', address: '', description: '' });
      fetchAcademies();
    } catch (err: any) {
      console.error('Failed to create academy:', err);
      window.alert(err.response?.data?.message || 'Failed to create academy.');
    } finally {
      setSubmittingAcademy(false);
    }
  };

  const fetchAcademies = async () => {
    setLoading(true);
    try {
      const res = await academiesService.getAcademies({
        verified: verifiedFilter || undefined,
        page: meta.page,
        limit: meta.limit,
      });
      setAcademies(Array.isArray(res.data) ? res.data : []);
      setMeta(res.meta || { page: 1, limit: 20, total: 0, totalPages: 1 });
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchAcademies();
  }, [meta.page, verifiedFilter]);

  const handleVerify = async (id: string, status: 'APPROVED' | 'REJECTED') => {
    try {
      await academiesService.updateVerification(id, status);
      fetchAcademies();
    } catch (err) {
      console.error(err);
    }
  };

  const handleDeleteAcademy = async () => {
    if (!targetDeleteAcademy) return;
    setDeleteLoading(true);
    try {
      await academiesService.deleteAcademy(targetDeleteAcademy.id);
      setDeleteConfirmOpen(false);
      setTargetDeleteAcademy(null);
      fetchAcademies();
    } catch (err) {
      console.error('Failed to delete academy:', err);
    } finally {
      setDeleteLoading(false);
    }
  };

  const mapItems: LocationMapItem[] = academies
    .filter((a) => a.latitude !== undefined && a.longitude !== undefined && a.latitude !== null && a.longitude !== null)
    .map((a) => ({
      id: a.id,
      name: a.academyName,
      latitude: a.latitude!,
      longitude: a.longitude!,
      subtitle: `${a.city || 'Location'}, ${a.state || ''}`,
      category: a.verificationStatus,
    }));

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Academy Moderation & Verification</h2>
          <p className="text-xs text-slate-400 mt-1">Review, approve, or reject sports academy verification requests.</p>
        </div>
        <div className="flex items-center gap-3">
          <Button size="sm" onClick={() => setIsAddModalOpen(true)}>
            <Plus className="w-4 h-4 mr-1.5" />
            Add New Academy
          </Button>
          <Button
            variant={showMap ? 'primary' : 'outline'}
            size="sm"
            onClick={() => setShowMap(!showMap)}
          >
            <Map className="w-4 h-4 mr-1.5" />
            {showMap ? 'Hide Map' : 'OpenStreetMap View'}
          </Button>
          <select
            value={verifiedFilter}
            onChange={(e) => setVerifiedFilter(e.target.value)}
            className="bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
          >
            <option value="">All Verification Statuses</option>
            <option value="false">Pending Verification</option>
            <option value="true">Verified Academies</option>
          </select>
        </div>
      </div>

      {showMap && (
        <Card title="OpenStreetMap Academy Locations">
          <LocationMap items={mapItems} height="350px" />
        </Card>
      )}

      <Card title={`Registered Academies (${meta.total})`}>
        {loading ? (
          <TableSkeleton />
        ) : academies.length === 0 ? (
          <EmptyState title="No academies found" description="Try selecting a different verification filter." />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs text-slate-300">
              <thead className="bg-slate-950/60 text-slate-400 uppercase tracking-wider text-[10px]">
                <tr>
                  <th className="py-3 px-4">Academy Name</th>
                  <th className="py-3 px-4">Location</th>
                  <th className="py-3 px-4">Owner</th>
                  <th className="py-3 px-4">Verification</th>
                  <th className="py-3 px-4 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60">
                {academies.map((a) => (
                  <tr key={a.id} className="hover:bg-slate-800/40 transition-colors">
                    <td className="py-3 px-4 font-semibold text-slate-100">{a.academyName}</td>
                    <td className="py-3 px-4 text-slate-400">
                      <div className="flex items-center gap-1">
                        <MapPin className="w-3.5 h-3.5 text-slate-500 shrink-0" />
                        <span>{a.city || 'N/A'}, {a.state || 'N/A'}</span>
                      </div>
                    </td>
                    <td className="py-3 px-4 text-slate-400">{a.owner?.name || 'Owner'}</td>
                    <td className="py-3 px-4">
                      <Badge variant={a.verificationStatus === 'VERIFIED' ? 'success' : a.verificationStatus === 'REJECTED' ? 'danger' : 'warning'}>
                        {a.verificationStatus}
                      </Badge>
                    </td>
                    <td className="py-3 px-4 text-right space-x-2">
                      <Button
                        variant="outline"
                        size="sm"
                        onClick={async () => {
                          setSelectedAcademy(a);
                          try {
                            const full = await academiesService.getAcademyById(a.id);
                            if (full) setSelectedAcademy(full);
                          } catch (_) {}
                        }}
                        className="border-slate-700 text-slate-300 hover:text-white hover:bg-slate-800"
                      >
                        <Eye className="w-3.5 h-3.5 mr-1 text-indigo-400" /> Details
                      </Button>

                      {a.verificationStatus === 'PENDING' && (
                        <>
                          <Button variant="primary" size="sm" onClick={() => handleVerify(a.id, 'APPROVED')}>
                            <CheckCircle className="w-3.5 h-3.5 mr-1" /> Approve
                          </Button>
                          <Button variant="danger" size="sm" onClick={() => handleVerify(a.id, 'REJECTED')}>
                            <XCircle className="w-3.5 h-3.5 mr-1" /> Reject
                          </Button>
                        </>
                      )}

                      <Button
                        variant="danger"
                        size="sm"
                        title="Delete Academy"
                        onClick={() => {
                          setTargetDeleteAcademy(a);
                          setDeleteConfirmOpen(true);
                        }}
                      >
                        <Trash2 className="w-3.5 h-3.5 mr-1" /> Delete
                      </Button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>

      {/* ACADEMY DETAILS MODAL */}
      <Modal
        isOpen={!!selectedAcademy}
        onClose={() => setSelectedAcademy(null)}
        title={selectedAcademy?.academyName || 'Academy Details'}
        maxWidth="lg"
      >
        {selectedAcademy && (
          <div className="space-y-4 text-xs text-slate-300">
            {/* Header / Basic Info */}
            <div className="bg-slate-950/80 p-3.5 rounded-xl border border-slate-800 flex items-start justify-between gap-3">
              <div>
                <h4 className="text-base font-bold text-slate-100">{selectedAcademy.academyName}</h4>
                <p className="text-slate-400 text-[11px] mt-0.5">{selectedAcademy.description || 'Sports training academy facility.'}</p>
              </div>
              <Badge
                variant={
                  selectedAcademy.verificationStatus === 'VERIFIED'
                    ? 'success'
                    : selectedAcademy.verificationStatus === 'REJECTED'
                    ? 'danger'
                    : 'warning'
                }
              >
                {selectedAcademy.verificationStatus}
              </Badge>
            </div>

            {/* Owner & Contact Grid */}
            <div className="grid grid-cols-2 gap-3 bg-slate-950/60 p-3.5 rounded-xl border border-slate-800">
              <div>
                <span className="text-slate-400 flex items-center gap-1">
                  <User className="w-3.5 h-3.5 text-indigo-400" /> Owner Name:
                </span>
                <p className="font-semibold text-slate-100 mt-0.5">{selectedAcademy.owner?.name || 'Owner'}</p>
              </div>
              <div>
                <span className="text-slate-400 flex items-center gap-1">
                  <Phone className="w-3.5 h-3.5 text-indigo-400" /> Phone:
                </span>
                <p className="font-semibold text-slate-100 mt-0.5">{selectedAcademy.phone || selectedAcademy.owner?.mobile || 'N/A'}</p>
              </div>
              <div>
                <span className="text-slate-400 flex items-center gap-1">
                  <Mail className="w-3.5 h-3.5 text-indigo-400" /> Email:
                </span>
                <p className="font-semibold text-slate-100 mt-0.5">{selectedAcademy.email || selectedAcademy.owner?.email || 'N/A'}</p>
              </div>
              <div>
                <span className="text-slate-400 flex items-center gap-1">
                  <Clock className="w-3.5 h-3.5 text-indigo-400" /> Registered On:
                </span>
                <p className="font-semibold text-slate-100 mt-0.5">
                  {selectedAcademy.createdAt
                    ? new Date(selectedAcademy.createdAt).toLocaleDateString('en-IN', {
                        day: 'numeric',
                        month: 'short',
                        year: 'numeric',
                      })
                    : 'N/A'}
                </p>
              </div>
            </div>

            {/* Location & Coordinates */}
            <div className="bg-slate-950/60 p-3.5 rounded-xl border border-slate-800">
              <span className="text-slate-400 flex items-center gap-1">
                <MapPin className="w-3.5 h-3.5 text-indigo-400" /> Address & Location:
              </span>
              <p className="font-medium text-slate-200 mt-1">
                {selectedAcademy.address ? `${selectedAcademy.address}, ` : ''}
                {selectedAcademy.city || 'N/A'}, {selectedAcademy.state || 'N/A'} - {selectedAcademy.country || 'India'}
              </p>
              {selectedAcademy.latitude && selectedAcademy.longitude && (
                <p className="text-[11px] text-indigo-400 mt-1">
                  GPS: {selectedAcademy.latitude.toFixed(5)}, {selectedAcademy.longitude.toFixed(5)}
                </p>
              )}
            </div>

            {/* Sports Offered */}
            {selectedAcademy.academySports && selectedAcademy.academySports.length > 0 && (
              <div>
                <span className="text-slate-400 font-medium">Sports Programs Offered:</span>
                <div className="flex flex-wrap gap-1.5 mt-1.5">
                  {selectedAcademy.academySports.map((as: any, idx: number) => (
                    <span
                      key={idx}
                      className="px-2.5 py-1 rounded-lg bg-indigo-950/60 border border-indigo-800 text-indigo-300 font-medium text-[11px]"
                    >
                      ⚡ {as.sport?.name || as.sportId || 'Sport'}
                    </span>
                  ))}
                </div>
              </div>
            )}

            {/* Enrolled Students / Memberships */}
            <div>
              <div className="flex items-center justify-between mb-1.5">
                <span className="text-slate-300 font-semibold text-xs flex items-center gap-1.5">
                  🎓 Enrolled Students & Admissions ({selectedAcademy.memberships?.length || 0})
                </span>
              </div>
              {selectedAcademy.memberships && selectedAcademy.memberships.length > 0 ? (
                <div className="space-y-2 max-h-52 overflow-y-auto pr-1">
                  {selectedAcademy.memberships.map((m: any) => (
                    <div
                      key={m.id}
                      className="p-2.5 rounded-lg bg-slate-950/80 border border-slate-800 flex items-center justify-between"
                    >
                      <div>
                        <p className="font-semibold text-slate-200">
                          {m.player?.user?.name || 'Student Player'}
                        </p>
                        <p className="text-[11px] text-slate-400">
                          {m.player?.user?.mobile || m.player?.user?.email || 'N/A'} • {m.sport?.name || 'Sport'} ({m.planName || 'Plan'})
                        </p>
                      </div>
                      <div className="text-right">
                        <span className="text-emerald-400 font-bold text-xs">₹{m.fee}</span>
                        <div className="mt-0.5">
                          <Badge variant={m.status === 'ACTIVE' ? 'success' : 'warning'}>
                            {m.status}
                          </Badge>
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              ) : (
                <p className="text-slate-500 italic text-[11px] bg-slate-950/40 p-2.5 rounded-lg border border-slate-900">
                  No students currently enrolled in this academy.
                </p>
              )}
            </div>

            {/* Action Buttons */}
            <div className="flex justify-end gap-2 pt-3 border-t border-slate-800">
              {selectedAcademy.verificationStatus === 'PENDING' && (
                <>
                  <Button
                    variant="primary"
                    size="sm"
                    className="bg-emerald-600 hover:bg-emerald-500 text-white"
                    onClick={() => {
                      handleVerify(selectedAcademy.id, 'APPROVED');
                      setSelectedAcademy(null);
                    }}
                  >
                    <CheckCircle className="w-3.5 h-3.5 mr-1" /> Approve Academy
                  </Button>
                  <Button
                    variant="danger"
                    size="sm"
                    onClick={() => {
                      handleVerify(selectedAcademy.id, 'REJECTED');
                      setSelectedAcademy(null);
                    }}
                  >
                    <XCircle className="w-3.5 h-3.5 mr-1" /> Reject Request
                  </Button>
                </>
              )}
              <Button variant="outline" size="sm" onClick={() => setSelectedAcademy(null)}>
                Close
              </Button>
            </div>
          </div>
        )}
      </Modal>
      {/* DELETE CONFIRMATION MODAL */}
      <ConfirmModal
        isOpen={deleteConfirmOpen}
        onClose={() => setDeleteConfirmOpen(false)}
        onConfirm={handleDeleteAcademy}
        title="Delete Academy Permanently"
        message={`Are you sure you want to delete academy "${targetDeleteAcademy?.academyName}"? This action cannot be undone and will delete the academy and all associated records.`}
        confirmText="Delete Academy"
        confirmVariant="danger"
        isLoading={deleteLoading}
      />

      {/* Add Academy Modal */}
      <Modal isOpen={isAddModalOpen} onClose={() => setIsAddModalOpen(false)} title="Add New Sports Academy">
        <form onSubmit={handleCreateAcademy} className="space-y-4">
          <div>
            <label className="block text-xs text-slate-400 mb-1">Academy Name *</label>
            <input
              type="text"
              required
              value={newAcademy.academyName}
              onChange={(e) => setNewAcademy({ ...newAcademy, academyName: e.target.value })}
              placeholder="e.g. Champions Badminton Academy"
              className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
            />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className="block text-xs text-slate-400 mb-1">City</label>
              <input
                type="text"
                value={newAcademy.city}
                onChange={(e) => setNewAcademy({ ...newAcademy, city: e.target.value })}
                className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
              />
            </div>
            <div>
              <label className="block text-xs text-slate-400 mb-1">State</label>
              <input
                type="text"
                value={newAcademy.state}
                onChange={(e) => setNewAcademy({ ...newAcademy, state: e.target.value })}
                className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
              />
            </div>
          </div>
          <div>
            <label className="block text-xs text-slate-400 mb-1">Address</label>
            <input
              type="text"
              value={newAcademy.address}
              onChange={(e) => setNewAcademy({ ...newAcademy, address: e.target.value })}
              placeholder="e.g. Sports Complex, Andheri West"
              className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
            />
          </div>
          <div>
            <label className="block text-xs text-slate-400 mb-1">Description</label>
            <textarea
              value={newAcademy.description}
              onChange={(e) => setNewAcademy({ ...newAcademy, description: e.target.value })}
              placeholder="Overview of coaching facilities and training programs"
              className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200 h-20"
            />
          </div>
          <div className="flex justify-end gap-2 pt-2">
            <Button variant="ghost" type="button" onClick={() => setIsAddModalOpen(false)}>
              Cancel
            </Button>
            <Button variant="primary" type="submit" disabled={submittingAcademy}>
              {submittingAcademy ? 'Creating...' : 'Create Academy'}
            </Button>
          </div>
        </form>
      </Modal>
    </div>
  );
};
