import React, { useEffect, useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { adminService } from '../../services/admin.service';
import { User, Role } from '../../types/user';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { Skeleton } from '../../components/common/Skeleton';
import { ConfirmModal } from '../../components/common/ConfirmModal';
import {
  Shield,
  ArrowLeft,
  Mail,
  Phone,
  Calendar,
  MapPin,
  CheckCircle2,
  XCircle,
  Trash2,
  Trophy,
  Award,
  Building2,
  UserCheck,
  Activity,
  Clock,
  Briefcase,
  Layers,
} from 'lucide-react';

export const UserDetailPage: React.FC = () => {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);
  const [updatingRole, setUpdatingRole] = useState(false);
  const [statusConfirmOpen, setStatusConfirmOpen] = useState(false);
  const [deleteConfirmOpen, setDeleteConfirmOpen] = useState(false);
  const [actionLoading, setActionLoading] = useState(false);

  useEffect(() => {
    if (id) {
      adminService
        .getUserById(id)
        .then((data) => setUser(data))
        .catch((err) => console.error('Failed to fetch user detail:', err))
        .finally(() => setLoading(false));
    }
  }, [id]);

  const handleRoleChange = async (newRole: Role) => {
    if (!id || !user) return;
    setUpdatingRole(true);
    try {
      const updated = await adminService.updateUserRole(id, newRole);
      setUser((prev) => (prev ? { ...prev, role: updated.role } : null));
    } catch (err) {
      console.error('Failed to update role:', err);
    } finally {
      setUpdatingRole(false);
    }
  };

  const handleToggleStatus = async () => {
    if (!id || !user) return;
    setActionLoading(true);
    try {
      const updated = await adminService.updateUserStatus(id, !user.isActive);
      setUser((prev) => (prev ? { ...prev, isActive: updated.isActive } : null));
      setStatusConfirmOpen(false);
    } catch (err) {
      console.error('Failed to update status:', err);
    } finally {
      setActionLoading(false);
    }
  };

  const handleDeleteUser = async () => {
    if (!id) return;
    setActionLoading(true);
    try {
      await adminService.deleteUser(id);
      setDeleteConfirmOpen(false);
      navigate('/users');
    } catch (err) {
      console.error('Failed to delete user:', err);
    } finally {
      setActionLoading(false);
    }
  };

  if (loading) {
    return (
      <div className="space-y-4">
        <Skeleton className="h-10 w-48" />
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          <Skeleton className="h-80 w-full" />
          <Skeleton className="h-80 md:col-span-2 w-full" />
        </div>
      </div>
    );
  }

  if (!user) {
    return (
      <div className="p-12 text-center bg-slate-900 border border-slate-800 rounded-2xl space-y-4">
        <p className="text-slate-400 text-sm">User record not found in MySQL database.</p>
        <Button variant="outline" onClick={() => navigate('/users')}>
          <ArrowLeft className="w-4 h-4 mr-2" /> Back to Users List
        </Button>
      </div>
    );
  }

  const playerProf = user.playerProfile;
  const orgProf = user.organizerProfile;
  const coachProf = user.coachProfile;

  return (
    <div className="space-y-6">
      {/* Page Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div className="flex items-center gap-3">
          <Button variant="outline" size="sm" onClick={() => navigate('/users')}>
            <ArrowLeft className="w-4 h-4 mr-1" /> Back
          </Button>
          <div>
            <h2 className="text-xl font-bold text-slate-100 flex items-center gap-2">
              Customer Inspection Profile
            </h2>
            <p className="text-xs text-slate-400">ID: {user.id}</p>
          </div>
        </div>
        <div className="flex items-center gap-2">
          <Button
            variant={user.isActive ? 'outline' : 'secondary'}
            size="sm"
            onClick={() => setStatusConfirmOpen(true)}
          >
            {user.isActive ? 'Deactivate Account' : 'Activate Account'}
          </Button>
          <Button
            variant="danger"
            size="sm"
            onClick={() => setDeleteConfirmOpen(true)}
            className="flex items-center gap-1.5"
          >
            <Trash2 className="w-4 h-4" /> Delete Account
          </Button>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Left Column: Basic & Contact Info Card */}
        <div className="space-y-6">
          <Card className="text-center space-y-4">
            <div className="relative inline-block">
              {playerProf?.profileImage || coachProf?.profileImageUrl ? (
                <img
                  src={playerProf?.profileImage || coachProf?.profileImageUrl}
                  alt={user.name}
                  className="w-24 h-24 rounded-full mx-auto border-2 border-blue-500/40 object-cover"
                />
              ) : (
                <div className="w-24 h-24 mx-auto rounded-full bg-blue-600/20 border-2 border-blue-500/30 flex items-center justify-center text-blue-400 font-bold text-3xl">
                  {user.name.slice(0, 2).toUpperCase()}
                </div>
              )}
            </div>

            <div>
              <h3 className="text-lg font-bold text-slate-100">{user.name}</h3>
              <p className="text-xs text-slate-400 mt-0.5">{user.email}</p>
            </div>

            <div className="flex items-center justify-center gap-2 pt-1">
              <Badge
                variant={
                  user.role === 'ADMIN'
                    ? 'danger'
                    : user.role === 'COACH'
                    ? 'info'
                    : user.role === 'ORGANIZER'
                    ? 'warning'
                    : 'neutral'
                }
              >
                {user.role}
              </Badge>
              <Badge variant={user.isActive ? 'success' : 'danger'}>
                {user.isActive ? 'Active' : 'Deactivated'}
              </Badge>
              <Badge variant={user.isVerified ? 'success' : 'warning'}>
                {user.isVerified ? 'Verified' : 'Pending Verification'}
              </Badge>
            </div>

            <div className="pt-4 border-t border-slate-800 space-y-3 text-left text-xs">
              <div className="flex items-center justify-between text-slate-300">
                <span className="text-slate-500 flex items-center gap-1.5">
                  <Mail className="w-3.5 h-3.5 text-blue-400" /> Email
                </span>
                <span className="font-mono text-slate-200">{user.email}</span>
              </div>

              <div className="flex items-center justify-between text-slate-300">
                <span className="text-slate-500 flex items-center gap-1.5">
                  <Phone className="w-3.5 h-3.5 text-emerald-400" /> Mobile
                </span>
                <span className="font-mono text-slate-200">{user.mobile || 'Not provided'}</span>
              </div>

              <div className="flex items-center justify-between text-slate-300">
                <span className="text-slate-500 flex items-center gap-1.5">
                  <Calendar className="w-3.5 h-3.5 text-amber-400" /> Registration Date
                </span>
                <span>{new Date(user.createdAt).toLocaleString()}</span>
              </div>

              <div className="flex items-center justify-between text-slate-300">
                <span className="text-slate-500 flex items-center gap-1.5">
                  <Clock className="w-3.5 h-3.5 text-purple-400" /> Last Updated
                </span>
                <span>{new Date(user.updatedAt).toLocaleString()}</span>
              </div>
            </div>
          </Card>

          {/* Location Information Card */}
          <Card title="Location & Address Information">
            <div className="space-y-3 text-xs">
              <div className="flex items-center justify-between text-slate-300">
                <span className="text-slate-500 flex items-center gap-1.5">
                  <MapPin className="w-3.5 h-3.5 text-rose-400" /> State / UT
                </span>
                <span className="font-semibold text-slate-100">
                  {user.state && user.state !== 'Not provided'
                    ? user.state
                    : orgProf?.state || playerProf?.state || coachProf?.state || 'Not provided'}
                </span>
              </div>

              <div className="flex items-center justify-between text-slate-300">
                <span className="text-slate-500 flex items-center gap-1.5">
                  <Building2 className="w-3.5 h-3.5 text-blue-400" /> District / City
                </span>
                <span className="font-semibold text-slate-100">
                  {user.district && user.district !== 'Not provided'
                    ? user.district
                    : orgProf?.city || playerProf?.city || coachProf?.city || 'Not provided'}
                </span>
              </div>

              <div className="flex items-center justify-between text-slate-300">
                <span className="text-slate-500">Country</span>
                <span className="text-slate-200">
                  {user.country && user.country !== 'Not provided'
                    ? user.country
                    : orgProf?.country || playerProf?.country || coachProf?.country || 'India'}
                </span>
              </div>

              <div className="flex items-center justify-between text-slate-300">
                <span className="text-slate-500">Address</span>
                <span className="text-slate-400">
                  {user.address && user.address !== 'Not provided'
                    ? user.address
                    : orgProf?.address ||
                      playerProf?.address ||
                      coachProf?.address ||
                      (user.tournaments && user.tournaments.length > 0
                        ? user.tournaments[0].location || user.tournaments[0].city
                        : 'Not provided')}
                </span>
              </div>
            </div>
          </Card>

          {/* Account Role Override Management */}
          <Card title="Administrative Role Controls">
            <p className="text-xs text-slate-400 mb-3">
              Override access level and system permissions for this user account.
            </p>
            <div className="flex flex-wrap gap-2">
              {(['PLAYER', 'ORGANIZER', 'COACH', 'ADMIN'] as Role[]).map((r) => (
                <Button
                  key={r}
                  variant={user.role === r ? 'primary' : 'outline'}
                  size="sm"
                  disabled={user.role === r || updatingRole}
                  onClick={() => handleRoleChange(r)}
                >
                  {r}
                </Button>
              ))}
            </div>
          </Card>
        </div>

        {/* Right Columns: Sports Profile, Teams, Achievements & Activity */}
        <div className="lg:col-span-2 space-y-6">
          {/* Role-Specific Sports Profile Information */}
          {user.role === 'PLAYER' && playerProf && (
            <Card title="Player Profile & Preferences">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 text-xs">
                <div className="bg-slate-950 p-3 rounded-xl space-y-1">
                  <span className="text-slate-500">Preferred Sport</span>
                  <p className="font-bold text-slate-100">{playerProf.preferredSport || 'Not provided'}</p>
                </div>
                <div className="bg-slate-950 p-3 rounded-xl space-y-1">
                  <span className="text-slate-500">Experience Level</span>
                  <p className="font-bold text-slate-100">{playerProf.experience || 'Not provided'}</p>
                </div>
                <div className="bg-slate-950 p-3 rounded-xl space-y-1 sm:col-span-2">
                  <span className="text-slate-500">Player Bio</span>
                  <p className="text-slate-300">{playerProf.bio || 'Not provided'}</p>
                </div>
              </div>
            </Card>
          )}

          {user.role === 'ORGANIZER' && orgProf && (
            <Card title="Organizer Profile & Verification">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 text-xs">
                <div className="bg-slate-950 p-3 rounded-xl space-y-1">
                  <span className="text-slate-500">Organization Name</span>
                  <p className="font-bold text-slate-100">{orgProf.organizationName || 'Not provided'}</p>
                </div>
                <div className="bg-slate-950 p-3 rounded-xl space-y-1">
                  <span className="text-slate-500">Verification Status</span>
                  <p className="font-bold text-amber-400">{orgProf.verificationStatus || 'PENDING'}</p>
                </div>
                <div className="bg-slate-950 p-3 rounded-xl space-y-1 sm:col-span-2">
                  <span className="text-slate-500">Organization Description</span>
                  <p className="text-slate-300">{orgProf.description || 'Not provided'}</p>
                </div>
              </div>
            </Card>
          )}

          {user.role === 'COACH' && coachProf && (
            <Card title="Coach Professional Profile">
              <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 text-xs">
                <div className="bg-slate-950 p-3 rounded-xl space-y-1">
                  <span className="text-slate-500">Specialization</span>
                  <p className="font-bold text-slate-100">{coachProf.specialization || 'Not provided'}</p>
                </div>
                <div className="bg-slate-950 p-3 rounded-xl space-y-1">
                  <span className="text-slate-500">Experience (Years)</span>
                  <p className="font-bold text-slate-100">{coachProf.experienceYears || 0} Years</p>
                </div>
                <div className="bg-slate-950 p-3 rounded-xl space-y-1">
                  <span className="text-slate-500">Average Rating</span>
                  <p className="font-bold text-amber-400">★ {coachProf.ratingAverage || 0.0}</p>
                </div>
              </div>
            </Card>
          )}

          {/* Teams & Academies Associated */}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-6">
            <Card title="Associated Teams">
              {user.teams && user.teams.length > 0 ? (
                <div className="space-y-2 text-xs">
                  {user.teams.map((t) => (
                    <div key={t.id} className="p-2.5 bg-slate-950 rounded-lg flex items-center justify-between">
                      <div>
                        <div className="font-semibold text-slate-100">{t.name}</div>
                        <div className="text-[10px] text-slate-500">{t.city}, {t.state}</div>
                      </div>
                      <Badge variant="info">Team</Badge>
                    </div>
                  ))}
                </div>
              ) : (
                <p className="text-xs text-slate-500">Not provided (No teams created yet)</p>
              )}
            </Card>

            <Card title="Tournaments & Leagues">
              {user.tournaments && user.tournaments.length > 0 ? (
                <div className="space-y-2 text-xs">
                  {user.tournaments.map((tour) => (
                    <div key={tour.id} className="p-2.5 bg-slate-950 rounded-lg flex items-center justify-between">
                      <div>
                        <div className="font-semibold text-slate-100">{tour.name}</div>
                        <div className="text-[10px] text-slate-500">{tour.status}</div>
                      </div>
                      <Badge variant="warning">Tournament</Badge>
                    </div>
                  ))}
                </div>
              ) : (
                <p className="text-xs text-slate-500">Not provided (No tournaments organized yet)</p>
              )}
            </Card>
          </div>

          {/* Achievements & Statistics */}
          {playerProf?.statistics && playerProf.statistics.length > 0 && (
            <Card title="Player Performance Statistics">
              <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 text-xs">
                {playerProf.statistics.map((st: any) => (
                  <div key={st.id} className="p-3 bg-slate-950 rounded-xl space-y-1">
                    <span className="text-slate-500">{st.sport?.name || 'Sport'}</span>
                    <div className="text-sm font-bold text-emerald-400">{st.matchesPlayed} Matches</div>
                    <div className="text-[10px] text-slate-400">Wins: {st.wins} • Losses: {st.losses}</div>
                  </div>
                ))}
              </div>
            </Card>
          )}

          {/* Bookings & Recent Activity */}
          <Card title="Recent Ground Bookings & Activity">
            {user.bookings && user.bookings.length > 0 ? (
              <div className="space-y-2 text-xs">
                {user.bookings.map((b) => (
                  <div key={b.id} className="p-2.5 bg-slate-950 rounded-lg flex items-center justify-between">
                    <div>
                      <div className="font-semibold text-slate-100">{b.title}</div>
                      <div className="text-[10px] text-slate-500">{new Date(b.bookingDate).toLocaleDateString()}</div>
                    </div>
                    <div className="text-right">
                      <div className="font-bold text-emerald-400">₹{b.amount}</div>
                      <Badge variant={b.status === 'CONFIRMED' ? 'success' : 'neutral'}>{b.status}</Badge>
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <p className="text-xs text-slate-500">Not provided (No recent booking history)</p>
            )}
          </Card>
        </div>
      </div>

      {/* Status Toggle Modal */}
      <ConfirmModal
        isOpen={statusConfirmOpen}
        onClose={() => setStatusConfirmOpen(false)}
        onConfirm={handleToggleStatus}
        title={user.isActive ? 'Deactivate User Account' : 'Activate User Account'}
        message={`Are you sure you want to ${user.isActive ? 'deactivate' : 'activate'} "${user.name}" (${user.email})?`}
        confirmText={user.isActive ? 'Deactivate' : 'Activate'}
        confirmVariant={user.isActive ? 'danger' : 'primary'}
        isLoading={actionLoading}
      />

      {/* Delete User Confirmation Dialog */}
      <ConfirmModal
        isOpen={deleteConfirmOpen}
        onClose={() => setDeleteConfirmOpen(false)}
        onConfirm={handleDeleteUser}
        title="Delete User Account Permanently"
        message={`Are you sure you want to permanently delete user "${user.name}" (${user.email})? All associated MySQL profile data will be permanently removed. This action cannot be undone.`}
        confirmText="Delete User"
        confirmVariant="danger"
        isLoading={actionLoading}
      />
    </div>
  );
};
