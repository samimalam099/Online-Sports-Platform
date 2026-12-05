import React, { useEffect, useState } from 'react';
import { coachesService } from '../../services/coaches.service';
import { sportsApi } from '../../api/sports.api';
import { Coach } from '../../types/coach';
import { Sport } from '../../types/sport';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { TableSkeleton } from '../../components/common/Skeleton';
import { EmptyState } from '../../components/common/EmptyState';
import { Modal } from '../../components/common/Modal';
import { CheckCircle, XCircle, Plus, ShieldCheck } from 'lucide-react';

export const CoachesListPage: React.FC = () => {
  const [coaches, setCoaches] = useState<Coach[]>([]);
  const [sports, setSports] = useState<Sport[]>([]);
  const [meta, setMeta] = useState({ page: 1, limit: 10, total: 0, totalPages: 1 });
  const [verifiedFilter, setVerifiedFilter] = useState('');
  const [loading, setLoading] = useState(true);

  // Add Modal State with ALL Coach Fields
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
  const [successMsg, setSuccessMsg] = useState<string | null>(null);

  const fetchCoaches = async () => {
    setLoading(true);
    try {
      const res = await coachesService.getCoaches({
        verified: verifiedFilter || undefined,
        page: meta.page,
        limit: meta.limit,
      });
      setCoaches(Array.isArray(res.data) ? res.data : []);
      setMeta(res.meta || { page: 1, limit: 20, total: 0, totalPages: 1 });
    } catch (err) {
      console.error('Error fetching coaches:', err);
    } finally {
      setLoading(false);
    }
  };

  const fetchSports = async () => {
    try {
      const data = await sportsApi.getSports();
      setSports(data);
      if (data.length > 0 && !newCoach.sportId) {
        setNewCoach((prev) => ({ ...prev, sportId: data[0].id }));
      }
    } catch (err) {
      console.error('Error fetching sports:', err);
    }
  };

  useEffect(() => {
    fetchCoaches();
    fetchSports();
  }, [meta.page, verifiedFilter]);

  const handleVerify = async (id: string, status: 'APPROVED' | 'REJECTED') => {
    try {
      await coachesService.updateVerification(id, status);
      fetchCoaches();
    } catch (err) {
      console.error(err);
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
      setIsAddModalOpen(false);
      setSuccessMsg(`Coach profile "${newCoach.name.trim()}" created successfully.`);
      setTimeout(() => setSuccessMsg(null), 4000);
      setNewCoach({
        name: '',
        email: '',
        phone: '',
        sportId: sports.length > 0 ? sports[0].id : '',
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
      fetchCoaches();
    } catch (err: any) {
      const msg = err?.response?.data?.message || err?.message || 'Failed to create coach profile.';
      setFormError(Array.isArray(msg) ? msg.join(', ') : String(msg));
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-slate-100 flex items-center gap-2">
            <ShieldCheck className="w-6 h-6 text-emerald-400" />
            Coach Management & Verification
          </h2>
          <p className="text-xs text-slate-400 mt-1">
            Create full coach profiles and verify registrations connected directly to MySQL.
          </p>
        </div>
        <div className="flex items-center gap-3">
          <select
            value={verifiedFilter}
            onChange={(e) => setVerifiedFilter(e.target.value)}
            className="bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200 focus:outline-none focus:border-emerald-500"
          >
            <option value="">All Verification Statuses</option>
            <option value="PENDING">Pending Verification</option>
            <option value="VERIFIED">Verified Coaches</option>
            <option value="REJECTED">Rejected Coaches</option>
          </select>
          <Button onClick={() => setIsAddModalOpen(true)}>
            <Plus className="w-4 h-4 mr-1.5" /> Add New Coach
          </Button>
        </div>
      </div>

      <Card title={`Registered Coaches (${meta.total})`}>
        {loading ? (
          <TableSkeleton />
        ) : coaches.length === 0 ? (
          <EmptyState title="No coaches found" description="Try selecting a different verification filter or click 'Add New Coach'." />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs text-slate-300">
              <thead className="bg-slate-950/60 text-slate-400 uppercase tracking-wider text-[10px]">
                <tr>
                  <th className="py-3 px-4">Coach Name</th>
                  <th className="py-3 px-4">Sport / Specialization</th>
                  <th className="py-3 px-4">Mode</th>
                  <th className="py-3 px-4">Experience</th>
                  <th className="py-3 px-4">Rate (₹)</th>
                  <th className="py-3 px-4">Verification</th>
                  <th className="py-3 px-4 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60">
                {coaches.map((c) => (
                  <tr key={c.id} className="hover:bg-slate-800/40">
                    <td className="py-3 px-4 font-semibold text-slate-100">
                      <div>{c.user?.name || 'Coach Profile'}</div>
                      <div className="text-[10px] text-slate-400">{c.user?.email || c.email || c.city || 'India'}</div>
                    </td>
                    <td className="py-3 px-4 text-slate-300">
                      <span className="font-medium text-emerald-400">{c.sport?.name || 'General'}</span> - {c.specialization}
                    </td>
                    <td className="py-3 px-4">
                      <span className="px-2 py-0.5 rounded text-[10px] bg-slate-800 text-slate-200 border border-slate-700">
                        {c.mode || 'BOTH'}
                      </span>
                    </td>
                    <td className="py-3 px-4 text-slate-400">{c.experienceYears} Yrs</td>
                    <td className="py-3 px-4 font-semibold text-slate-200">₹{c.hourlyRate}/hr</td>
                    <td className="py-3 px-4">
                      <Badge variant={c.verificationStatus === 'VERIFIED' ? 'success' : c.verificationStatus === 'REJECTED' ? 'danger' : 'warning'}>
                        {c.verificationStatus}
                      </Badge>
                    </td>
                    <td className="py-3 px-4 text-right space-x-2">
                      {c.verificationStatus === 'PENDING' && (
                        <>
                          <Button variant="primary" size="sm" onClick={() => handleVerify(c.id, 'APPROVED')}>
                            <CheckCircle className="w-3.5 h-3.5 mr-1" /> Approve
                          </Button>
                          <Button variant="danger" size="sm" onClick={() => handleVerify(c.id, 'REJECTED')}>
                            <XCircle className="w-3.5 h-3.5 mr-1" /> Reject
                          </Button>
                        </>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>

      {successMsg && (
        <div className="px-4 py-3 rounded-lg bg-emerald-500/10 border border-emerald-500/30 text-emerald-300 text-xs font-medium">
          {successMsg}
        </div>
      )}

      {/* Add New Coach Modal with ALL Fields */}
      <Modal
        isOpen={isAddModalOpen}
        onClose={() => {
          setFormError(null);
          setIsAddModalOpen(false);
        }}
        title="Add New Coach Profile"
        maxWidth="xl"
      >
        <form onSubmit={handleCreateCoach} className="space-y-4 max-h-[75vh] overflow-y-auto pr-1">
          {formError && (
            <div className="p-3 rounded-lg bg-rose-500/10 border border-rose-500/30 text-rose-300 text-xs">
              {formError}
            </div>
          )}
          {/* User Account Info */}
          <div className="bg-slate-900/80 p-3.5 rounded-lg border border-slate-800 space-y-3">
            <h4 className="text-xs font-semibold text-slate-300 uppercase tracking-wider">Coach Personal & Account Details</h4>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div className="sm:col-span-2">
                <label className="block text-xs text-slate-400 mb-1">Coach Name *</label>
                <input
                  type="text"
                  required
                  value={newCoach.name}
                  onChange={(e) => setNewCoach({ ...newCoach, name: e.target.value })}
                  placeholder="e.g. Coach Rahul Sharma"
                  className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
                />
              </div>
              <div>
                <label className="block text-xs text-slate-400 mb-1">Email Address</label>
                <input
                  type="email"
                  value={newCoach.email}
                  onChange={(e) => setNewCoach({ ...newCoach, email: e.target.value })}
                  placeholder="coach.rahul@example.com"
                  className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
                />
              </div>
              <div>
                <label className="block text-xs text-slate-400 mb-1">Phone Number</label>
                <input
                  type="tel"
                  value={newCoach.phone}
                  onChange={(e) => setNewCoach({ ...newCoach, phone: e.target.value })}
                  placeholder="+91 98765 43210"
                  className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
                />
              </div>
            </div>
          </div>

          {/* Sport & Specialization */}
          <div className="bg-slate-900/80 p-3 rounded-lg border border-slate-800 space-y-3">
            <h4 className="text-xs font-semibold text-slate-300 uppercase tracking-wider">Sport & Coaching Expertise</h4>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div>
                <label className="block text-xs text-slate-400 mb-1">Primary Sport</label>
                <select
                  value={newCoach.sportId}
                  onChange={(e) => setNewCoach({ ...newCoach, sportId: e.target.value })}
                  className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
                >
                  <option value="">-- Select Sport --</option>
                  {sports.map((s) => (
                    <option key={s.id} value={s.id}>
                      {s.name}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-xs text-slate-400 mb-1">Specialization / Role *</label>
                <input
                  type="text"
                  required
                  value={newCoach.specialization}
                  onChange={(e) => setNewCoach({ ...newCoach, specialization: e.target.value })}
                  placeholder="e.g. Fast Bowling & Youth Development"
                  className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
                />
              </div>
            </div>

            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="block text-xs text-slate-400 mb-1">Experience (Years)</label>
                <input
                  type="number"
                  min="0"
                  value={newCoach.experienceYears}
                  onChange={(e) => setNewCoach({ ...newCoach, experienceYears: Number(e.target.value) })}
                  className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
                />
              </div>
              <div>
                <label className="block text-xs text-slate-400 mb-1">Hourly Rate (₹)</label>
                <input
                  type="number"
                  min="0"
                  step="50"
                  value={newCoach.hourlyRate}
                  onChange={(e) => setNewCoach({ ...newCoach, hourlyRate: Number(e.target.value) })}
                  className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
                />
              </div>
            </div>
          </div>

          {/* Coaching Mode & Availability */}
          <div className="bg-slate-900/80 p-3 rounded-lg border border-slate-800 space-y-3">
            <h4 className="text-xs font-semibold text-slate-300 uppercase tracking-wider">Coaching Mode & Online/Offline Status</h4>
            <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
              <div>
                <label className="block text-xs text-slate-400 mb-1">Coaching Mode</label>
                <select
                  value={newCoach.mode}
                  onChange={(e) => {
                    const m = e.target.value as 'ONLINE' | 'OFFLINE' | 'BOTH';
                    setNewCoach({
                      ...newCoach,
                      mode: m,
                      onlineEnabled: m === 'ONLINE' || m === 'BOTH',
                      offlineEnabled: m === 'OFFLINE' || m === 'BOTH',
                    });
                  }}
                  className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
                >
                  <option value="BOTH">BOTH (Online & Offline)</option>
                  <option value="ONLINE">ONLINE ONLY</option>
                  <option value="OFFLINE">OFFLINE ONLY</option>
                </select>
              </div>

              <div className="flex items-center gap-2 pt-4">
                <input
                  type="checkbox"
                  id="onlineEnabled"
                  checked={newCoach.onlineEnabled}
                  onChange={(e) => setNewCoach({ ...newCoach, onlineEnabled: e.target.checked })}
                  className="rounded border-slate-800 bg-slate-950 text-emerald-500 focus:ring-emerald-500"
                />
                <label htmlFor="onlineEnabled" className="text-xs text-slate-300">
                  Enable Online Coaching
                </label>
              </div>

              <div className="flex items-center gap-2 pt-4">
                <input
                  type="checkbox"
                  id="offlineEnabled"
                  checked={newCoach.offlineEnabled}
                  onChange={(e) => setNewCoach({ ...newCoach, offlineEnabled: e.target.checked })}
                  className="rounded border-slate-800 bg-slate-950 text-emerald-500 focus:ring-emerald-500"
                />
                <label htmlFor="offlineEnabled" className="text-xs text-slate-300">
                  Enable Offline Coaching
                </label>
              </div>
            </div>
          </div>

          {/* Location Details */}
          <div className="bg-slate-900/80 p-3 rounded-lg border border-slate-800 space-y-3">
            <h4 className="text-xs font-semibold text-slate-300 uppercase tracking-wider">Location & Address Details</h4>
            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="block text-xs text-slate-400 mb-1">City</label>
                <input
                  type="text"
                  value={newCoach.city}
                  onChange={(e) => setNewCoach({ ...newCoach, city: e.target.value })}
                  placeholder="e.g. Jaipur"
                  className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
                />
              </div>
              <div>
                <label className="block text-xs text-slate-400 mb-1">State</label>
                <input
                  type="text"
                  value={newCoach.state}
                  onChange={(e) => setNewCoach({ ...newCoach, state: e.target.value })}
                  placeholder="e.g. Rajasthan"
                  className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
                />
              </div>
            </div>
            <div>
              <label className="block text-xs text-slate-400 mb-1">Full Location / Ground Address</label>
              <input
                type="text"
                value={newCoach.locationAddress}
                onChange={(e) => setNewCoach({ ...newCoach, locationAddress: e.target.value })}
                placeholder="e.g. National Sports Academy, Sector 4, Bangalore"
                className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
              />
            </div>
          </div>

          {/* Qualifications & Certifications */}
          <div className="bg-slate-900/80 p-3 rounded-lg border border-slate-800 space-y-3">
            <h4 className="text-xs font-semibold text-slate-300 uppercase tracking-wider">Qualifications & Certifications</h4>
            <div>
              <label className="block text-xs text-slate-400 mb-1">Qualifications</label>
              <input
                type="text"
                value={newCoach.qualification}
                onChange={(e) => setNewCoach({ ...newCoach, qualification: e.target.value })}
                placeholder="e.g. NIS Certified, BCCI Level 2 Coach"
                className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
              />
            </div>
            <div>
              <label className="block text-xs text-slate-400 mb-1">Certifications / Badges</label>
              <input
                type="text"
                value={newCoach.certifications}
                onChange={(e) => setNewCoach({ ...newCoach, certifications: e.target.value })}
                placeholder="e.g. High Performance Cricket Coach Level 3"
                className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
              />
            </div>
            <div>
              <label className="block text-xs text-slate-400 mb-1">Bio / Profile Overview</label>
              <textarea
                value={newCoach.bio}
                onChange={(e) => setNewCoach({ ...newCoach, bio: e.target.value })}
                placeholder="Detailed bio, achievements, and coaching philosophy..."
                className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200 h-20"
              />
            </div>
          </div>

          <div className="flex justify-end gap-2 pt-2">
            <Button variant="ghost" type="button" onClick={() => setIsAddModalOpen(false)}>
              Cancel
            </Button>
            <Button variant="primary" type="submit" disabled={submitting}>
              {submitting ? 'Saving Coach...' : 'Create & Verify Coach Profile'}
            </Button>
          </div>
        </form>
      </Modal>
    </div>
  );
};
