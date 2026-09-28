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
import { CheckCircle, XCircle, Plus, ShieldCheck, Zap, CheckSquare } from 'lucide-react';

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
    city: 'Bangalore',
    state: 'Karnataka',
    locationAddress: '',
    qualification: '',
    certifications: '',
    bio: '',
    verificationStatus: 'VERIFIED',
  });
  const [submitting, setSubmitting] = useState(false);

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

  // Auto-Fill Sample Data Helper
  const handleAutoFill = () => {
    const randomCode = Math.floor(1000 + Math.random() * 9000);
    setNewCoach({
      name: `Coach Alex Vance ${randomCode}`,
      email: `coach.alex.${randomCode}@playxera.com`,
      phone: `+91 98765 ${randomCode}`,
      sportId: sports.length > 0 ? sports[0].id : '',
      specialization: 'Senior High-Performance & Fitness Coach',
      experienceYears: 8,
      hourlyRate: 1200,
      mode: 'BOTH',
      onlineEnabled: true,
      offlineEnabled: true,
      city: 'Bangalore',
      state: 'Karnataka',
      locationAddress: 'Kanteerava Indoor Sports Complex, Bangalore',
      qualification: 'BCCI / NIS Level 3 Senior Certified Coach',
      certifications: 'International High Performance Conditioning Badge',
      bio: 'Professional coach with 8+ years experience guiding state & national level players.',
      verificationStatus: 'VERIFIED',
    });
  };

  // Auto Mode Handlers
  const handleModeChange = (modeVal: 'ONLINE' | 'OFFLINE' | 'BOTH') => {
    if (modeVal === 'BOTH') {
      setNewCoach((prev) => ({ ...prev, mode: 'BOTH', onlineEnabled: true, offlineEnabled: true }));
    } else if (modeVal === 'ONLINE') {
      setNewCoach((prev) => ({ ...prev, mode: 'ONLINE', onlineEnabled: true, offlineEnabled: false }));
    } else if (modeVal === 'OFFLINE') {
      setNewCoach((prev) => ({ ...prev, mode: 'OFFLINE', onlineEnabled: false, offlineEnabled: true }));
    }
  };

  const handleToggleOnline = (checked: boolean) => {
    setNewCoach((prev) => {
      const newOnline = checked;
      const newOffline = prev.offlineEnabled;
      let newMode: 'ONLINE' | 'OFFLINE' | 'BOTH' = 'BOTH';
      if (newOnline && newOffline) newMode = 'BOTH';
      else if (newOnline) newMode = 'ONLINE';
      else if (newOffline) newMode = 'OFFLINE';
      return { ...prev, onlineEnabled: newOnline, mode: newMode };
    });
  };

  const handleToggleOffline = (checked: boolean) => {
    setNewCoach((prev) => {
      const newOffline = checked;
      const newOnline = prev.onlineEnabled;
      let newMode: 'ONLINE' | 'OFFLINE' | 'BOTH' = 'BOTH';
      if (newOnline && newOffline) newMode = 'BOTH';
      else if (newOnline) newMode = 'ONLINE';
      else if (newOffline) newMode = 'OFFLINE';
      return { ...prev, offlineEnabled: newOffline, mode: newMode };
    });
  };

  const handleSelectAllModes = () => {
    setNewCoach((prev) => ({ ...prev, mode: 'BOTH', onlineEnabled: true, offlineEnabled: true }));
  };

  const handleCreateCoach = async (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    try {
      await coachesService.createCoach({
        ...newCoach,
        sportId: newCoach.sportId || undefined,
      });
      setIsAddModalOpen(false);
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
        city: 'Bangalore',
        state: 'Karnataka',
        locationAddress: '',
        qualification: '',
        certifications: '',
        bio: '',
        verificationStatus: 'VERIFIED',
      });
      await fetchCoaches();
    } catch (err) {
      console.error('Failed to create coach profile:', err);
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

      {/* Add New Coach Modal with ALL Fields & Quick Presets */}
      <Modal isOpen={isAddModalOpen} onClose={() => setIsAddModalOpen(false)} title="Add New Coach Profile (Admin)">
        <div className="flex justify-between items-center mb-3 pb-2 border-b border-slate-800">
          <span className="text-xs text-slate-400">Fill details manually or use auto presets:</span>
          <Button variant="ghost" size="sm" onClick={handleAutoFill} className="text-emerald-400 border border-emerald-500/30 hover:bg-emerald-500/10">
            <Zap className="w-3.5 h-3.5 mr-1 text-emerald-400" /> Auto-Fill Sample Data
          </Button>
        </div>

        <form onSubmit={handleCreateCoach} className="space-y-4 max-h-[75vh] overflow-y-auto pr-1">
          {/* User Account Info */}
          <div className="bg-slate-900/80 p-3 rounded-lg border border-slate-800 space-y-3">
            <h4 className="text-xs font-semibold text-slate-300 uppercase tracking-wider">Coach Personal & Account Details</h4>
            <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
              <div>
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

          {/* Coaching Mode & Availability with Auto Toggles */}
          <div className="bg-slate-900/80 p-3 rounded-lg border border-slate-800 space-y-3">
            <div className="flex justify-between items-center">
              <h4 className="text-xs font-semibold text-slate-300 uppercase tracking-wider">Coaching Mode & Online/Offline Status</h4>
              <button
                type="button"
                onClick={handleSelectAllModes}
                className="text-[10px] text-emerald-400 hover:underline flex items-center gap-1 font-medium"
              >
                <CheckSquare className="w-3 h-3" /> Select All / Enable Both
              </button>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
              <div>
                <label className="block text-xs text-slate-400 mb-1">Coaching Mode</label>
                <select
                  value={newCoach.mode}
                  onChange={(e) => handleModeChange(e.target.value as 'ONLINE' | 'OFFLINE' | 'BOTH')}
                  className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200 focus:outline-none focus:border-emerald-500"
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
                  onChange={(e) => handleToggleOnline(e.target.checked)}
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
                  onChange={(e) => handleToggleOffline(e.target.checked)}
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
                  placeholder="e.g. Bangalore"
                  className="w-full bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
                />
              </div>
              <div>
                <label className="block text-xs text-slate-400 mb-1">State</label>
                <input
                  type="text"
                  value={newCoach.state}
                  onChange={(e) => setNewCoach({ ...newCoach, state: e.target.value })}
                  placeholder="e.g. Karnataka"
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
