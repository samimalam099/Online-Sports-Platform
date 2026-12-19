import React, { useEffect, useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { adminService } from '../../services/admin.service';
import { walletService } from '../../services/wallet.service';
import { User, Role } from '../../types/user';
import { WalletTransactionItem } from '../../types/wallet';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { Skeleton } from '../../components/common/Skeleton';
import { Modal } from '../../components/common/Modal';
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
  Wallet,
  CreditCard,
  PlusCircle,
  MinusCircle,
  ExternalLink,
  ArrowUpRight,
  ArrowDownLeft,
} from 'lucide-react';

export const UserDetailPage: React.FC = () => {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);
  const [updatingRole, setUpdatingRole] = useState(false);
  const [statusConfirmOpen, setStatusConfirmOpen] = useState(false);
  const [actionLoading, setActionLoading] = useState(false);
  const [deleteConfirmOpen, setDeleteConfirmOpen] = useState(false);
  const [deleteLoading, setDeleteLoading] = useState(false);

  // User Wallet & Financial States
  const [walletData, setWalletData] = useState<{ balance: number; totalAdded: number; totalSpent: number } | null>(null);
  const [walletTransactions, setWalletTransactions] = useState<WalletTransactionItem[]>([]);
  const [walletLoading, setWalletLoading] = useState(false);

  // Financial Adjustment Modal States
  const [walletModalOpen, setWalletModalOpen] = useState(false);
  const [walletAdjustType, setWalletAdjustType] = useState<'CREDIT' | 'DEBIT'>('CREDIT');
  const [walletAdjustAmount, setWalletAdjustAmount] = useState('');
  const [walletAdjustReason, setWalletAdjustReason] = useState('');
  const [walletAdjustSubmitting, setWalletAdjustSubmitting] = useState(false);
  const [walletMsg, setWalletMsg] = useState<{ type: 'success' | 'error'; text: string } | null>(null);

  const loadUserWallet = async (userId: string) => {
    setWalletLoading(true);
    try {
      const [walletRes, txRes] = await Promise.all([
        walletService.getWallets({ search: userId, limit: 1 }),
        walletService.getUserTransactions(userId, { limit: 5 }),
      ]);
      if (walletRes.items && walletRes.items.length > 0) {
        const item = walletRes.items[0];
        setWalletData({
          balance: Number(item.balance || 0),
          totalAdded: Number(item.totalAdded || 0),
          totalSpent: Number(item.totalSpent || 0),
        });
      } else {
        setWalletData({ balance: 0, totalAdded: 0, totalSpent: 0 });
      }
      setWalletTransactions(txRes.transactions || []);
    } catch (err) {
      console.error('Failed to fetch user wallet / transactions:', err);
    } finally {
      setWalletLoading(false);
    }
  };

  useEffect(() => {
    if (id) {
      adminService
        .getUserById(id)
        .then((data) => setUser(data))
        .catch((err) => console.error('Failed to fetch user detail:', err))
        .finally(() => setLoading(false));
      loadUserWallet(id);
    }
  }, [id]);

  const handleWalletAdjust = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!id) return;
    const numericAmt = parseFloat(walletAdjustAmount);
    if (isNaN(numericAmt) || numericAmt <= 0) {
      setWalletMsg({ type: 'error', text: 'Enter a valid amount greater than 0.' });
      return;
    }
    if (!walletAdjustReason.trim()) {
      setWalletMsg({ type: 'error', text: 'Please enter a mandatory audit reason / note.' });
      return;
    }

    setWalletAdjustSubmitting(true);
    setWalletMsg(null);
    try {
      await walletService.adjustBalance({
        userId: id,
        type: walletAdjustType,
        amount: numericAmt,
        reason: walletAdjustReason.trim(),
      });
      setWalletMsg({
        type: 'success',
        text: `Successfully ${walletAdjustType === 'CREDIT' ? 'credited' : 'debited'} ₹${numericAmt.toFixed(2)} to user account.`,
      });
      setWalletAdjustAmount('');
      setWalletAdjustReason('');
      await loadUserWallet(id);
      setTimeout(() => {
        setWalletModalOpen(false);
        setWalletMsg(null);
      }, 1200);
    } catch (err: any) {
      setWalletMsg({
        type: 'error',
        text: err.response?.data?.message || err.message || 'Failed to adjust balance.',
      });
    } finally {
      setWalletAdjustSubmitting(false);
    }
  };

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
    if (!id || !user) return;
    setDeleteLoading(true);
    try {
      await adminService.deleteUser(id);
      navigate('/users');
    } catch (err) {
      console.error('Failed to delete user:', err);
    } finally {
      setDeleteLoading(false);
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
      <div className="p-12 text-center bg-surface border border-line rounded-2xl space-y-4">
        <p className="text-ink-muted text-sm">User record not found in MySQL database.</p>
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
            <h2 className="text-xl font-bold text-ink-primary flex items-center gap-2">
              Customer Inspection Profile
            </h2>
            <p className="text-xs text-ink-muted">ID: {user.id}</p>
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
                <div className="w-24 h-24 mx-auto rounded-full bg-indigo-50 border-2 border-indigo-200 flex items-center justify-center text-accent font-bold text-3xl">
                  {user.name.slice(0, 2).toUpperCase()}
                </div>
              )}
            </div>

            <div>
              <h3 className="text-lg font-bold text-ink-primary">{user.name}</h3>
              <p className="text-xs text-ink-muted mt-0.5">{user.email}</p>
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

            <div className="pt-4 border-t border-line space-y-3 text-left text-xs">
              <div className="flex items-center justify-between text-ink-secondary">
                <span className="text-ink-muted flex items-center gap-1.5">
                  <Mail className="w-3.5 h-3.5 text-accent" /> Email
                </span>
                <span className="font-mono text-ink-primary">{user.email}</span>
              </div>

              <div className="flex items-center justify-between text-ink-secondary">
                <span className="text-ink-muted flex items-center gap-1.5">
                  <Phone className="w-3.5 h-3.5 text-brand" /> Mobile
                </span>
                <span className="font-mono text-ink-primary">{user.mobile || 'Not provided'}</span>
              </div>

              <div className="flex items-center justify-between text-ink-secondary">
                <span className="text-ink-muted flex items-center gap-1.5">
                  <Calendar className="w-3.5 h-3.5 text-amber-600" /> Registration Date
                </span>
                <span>{new Date(user.createdAt).toLocaleString()}</span>
              </div>

              <div className="flex items-center justify-between text-ink-secondary">
                <span className="text-ink-muted flex items-center gap-1.5">
                  <Clock className="w-3.5 h-3.5 text-purple-600" /> Last Updated
                </span>
                <span>{new Date(user.updatedAt).toLocaleString()}</span>
              </div>
            </div>
          </Card>

          {/* Location Information Card */}
          <Card title="Location & Address Information">
            <div className="space-y-3 text-xs">
              <div className="flex items-center justify-between text-ink-secondary">
                <span className="text-ink-muted flex items-center gap-1.5">
                  <MapPin className="w-3.5 h-3.5 text-rose-600" /> State / UT
                </span>
                <span className="font-semibold text-ink-primary">
                  {user.state && user.state !== 'Not provided'
                    ? user.state
                    : orgProf?.state || playerProf?.state || coachProf?.state || 'Not provided'}
                </span>
              </div>

              <div className="flex items-center justify-between text-ink-secondary">
                <span className="text-ink-muted flex items-center gap-1.5">
                  <Building2 className="w-3.5 h-3.5 text-accent" /> District / City
                </span>
                <span className="font-semibold text-ink-primary">
                  {user.district && user.district !== 'Not provided'
                    ? user.district
                    : orgProf?.city || playerProf?.city || coachProf?.city || 'Not provided'}
                </span>
              </div>

              <div className="flex items-center justify-between text-ink-secondary">
                <span className="text-ink-muted">Country</span>
                <span className="text-ink-primary">
                  {user.country && user.country !== 'Not provided'
                    ? user.country
                    : orgProf?.country || playerProf?.country || coachProf?.country || 'India'}
                </span>
              </div>

              <div className="flex items-center justify-between text-ink-secondary">
                <span className="text-ink-muted">Address</span>
                <span className="text-ink-muted">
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
            <p className="text-xs text-ink-muted mb-3">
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
          {/* User Wallet & Financial Account Card */}
          <Card
            title="Wallet & Financial Account"
            subtitle="Platform balance control, lifetime turnover, and transaction history"
            action={
              <div className="flex flex-wrap items-center gap-2">
                <Button
                  size="sm"
                  variant="outline"
                  onClick={() => {
                    setWalletAdjustType('CREDIT');
                    setWalletAdjustAmount('');
                    setWalletAdjustReason('');
                    setWalletMsg(null);
                    setWalletModalOpen(true);
                  }}
                  className="border-emerald-500/30 text-brand hover:bg-emerald-500/10 text-xs"
                >
                  <PlusCircle className="w-3.5 h-3.5 mr-1" /> Credit Money
                </Button>
                <Button
                  size="sm"
                  variant="outline"
                  onClick={() => {
                    setWalletAdjustType('DEBIT');
                    setWalletAdjustAmount('');
                    setWalletAdjustReason('');
                    setWalletMsg(null);
                    setWalletModalOpen(true);
                  }}
                  className="border-rose-500/30 text-rose-600 hover:bg-rose-500/10 text-xs"
                >
                  <MinusCircle className="w-3.5 h-3.5 mr-1" /> Debit Money
                </Button>
                <Button
                  size="sm"
                  variant="ghost"
                  onClick={() => navigate(`/wallets?search=${encodeURIComponent(user.email || user.id)}`)}
                  className="text-xs text-accent hover:text-blue-300 flex items-center gap-1"
                  title="Open full ledger in Finance Hub"
                >
                  <ExternalLink className="w-3.5 h-3.5" /> Finance Hub
                </Button>
              </div>
            }
          >
            {/* Wallet Balance Metrics */}
            <div className="grid grid-cols-1 sm:grid-cols-3 gap-3 mb-4">
              <div className="bg-surface-subtle/60 border border-emerald-500/20 p-3.5 rounded-xl space-y-1">
                <div className="flex items-center justify-between text-ink-muted text-xs">
                  <span>Available Balance</span>
                  <Wallet className="w-4 h-4 text-brand" />
                </div>
                <div className="text-xl font-bold font-mono text-brand">
                  ₹{(walletData?.balance ?? 0).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
                </div>
                <p className="text-[10px] text-ink-muted">Live platform wallet balance</p>
              </div>

              <div className="bg-surface-subtle/60 border border-line p-3.5 rounded-xl space-y-1">
                <div className="flex items-center justify-between text-ink-muted text-xs">
                  <span>Lifetime Added</span>
                  <ArrowDownLeft className="w-4 h-4 text-accent" />
                </div>
                <div className="text-xl font-bold font-mono text-accent">
                  ₹{(walletData?.totalAdded ?? 0).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
                </div>
                <p className="text-[10px] text-ink-muted">Total top-ups & credits</p>
              </div>

              <div className="bg-surface-subtle/60 border border-line p-3.5 rounded-xl space-y-1">
                <div className="flex items-center justify-between text-ink-muted text-xs">
                  <span>Total Spent</span>
                  <ArrowUpRight className="w-4 h-4 text-purple-600" />
                </div>
                <div className="text-xl font-bold font-mono text-purple-600">
                  ₹{(walletData?.totalSpent ?? 0).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
                </div>
                <p className="text-[10px] text-ink-muted">Bookings, fees & debits</p>
              </div>
            </div>

            {/* Recent Wallet Transactions */}
            <div className="space-y-2">
              <div className="flex items-center justify-between">
                <h4 className="text-xs font-semibold text-ink-secondary uppercase tracking-wider text-[11px]">
                  Recent Wallet Transactions
                </h4>
                {walletTransactions.length > 0 && (
                  <button
                    onClick={() => navigate(`/wallets?search=${encodeURIComponent(user.email || user.id)}`)}
                    className="text-[11px] text-accent hover:text-blue-300 font-medium"
                  >
                    View All →
                  </button>
                )}
              </div>

              {walletLoading ? (
                <div className="p-4 text-center text-xs text-ink-muted">Loading wallet ledger...</div>
              ) : walletTransactions.length === 0 ? (
                <div className="p-4 bg-surface-subtle/60 rounded-xl text-center text-xs text-ink-muted">
                  No wallet transactions recorded yet for this user.
                </div>
              ) : (
                <div className="overflow-x-auto">
                  <table className="w-full text-left text-xs text-ink-secondary">
                    <thead className="bg-surface-subtle/60 text-ink-muted uppercase tracking-wider text-[10px]">
                      <tr>
                        <th className="py-2.5 px-3">Type</th>
                        <th className="py-2.5 px-3">Amount</th>
                        <th className="py-2.5 px-3">Purpose / Note</th>
                        <th className="py-2.5 px-3">Status</th>
                        <th className="py-2.5 px-3 text-right">Date & Time</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-line">
                      {walletTransactions.map((tx) => (
                        <tr key={tx.id} className="hover:bg-surface-subtle/60">
                          <td className="py-2.5 px-3">
                            <Badge variant={tx.type === 'CREDIT' ? 'success' : 'danger'}>
                              {tx.type}
                            </Badge>
                          </td>
                          <td className="py-2.5 px-3 font-mono font-bold">
                            <span className={tx.type === 'CREDIT' ? 'text-brand' : 'text-rose-600'}>
                              {tx.type === 'CREDIT' ? '+' : '-'}₹{Number(tx.amount || 0).toFixed(2)}
                            </span>
                          </td>
                          <td className="py-2.5 px-3 text-ink-secondary max-w-xs truncate">
                            {tx.description || tx.category || 'Platform transaction'}
                          </td>
                          <td className="py-2.5 px-3">
                            <Badge variant={tx.status === 'SUCCESS' ? 'success' : tx.status === 'PENDING' ? 'warning' : 'danger'}>
                              {tx.status}
                            </Badge>
                          </td>
                          <td className="py-2.5 px-3 text-right text-ink-muted text-[11px]">
                            {new Date(tx.createdAt).toLocaleString()}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          </Card>

          {/* Role-Specific Sports Profile Information */}
          {user.role === 'PLAYER' && playerProf && (
            <Card title="Player Profile & Preferences">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 text-xs">
                <div className="bg-surface-subtle/60 p-3 rounded-xl space-y-1">
                  <span className="text-ink-muted">Preferred Sport</span>
                  <p className="font-bold text-ink-primary">{playerProf.preferredSport || 'Not provided'}</p>
                </div>
                <div className="bg-surface-subtle/60 p-3 rounded-xl space-y-1">
                  <span className="text-ink-muted">Experience Level</span>
                  <p className="font-bold text-ink-primary">{playerProf.experience || 'Not provided'}</p>
                </div>
                <div className="bg-surface-subtle/60 p-3 rounded-xl space-y-1 sm:col-span-2">
                  <span className="text-ink-muted">Player Bio</span>
                  <p className="text-ink-secondary">{playerProf.bio || 'Not provided'}</p>
                </div>
              </div>
            </Card>
          )}

          {user.role === 'ORGANIZER' && orgProf && (
            <Card title="Organizer Profile & Verification">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 text-xs">
                <div className="bg-surface-subtle/60 p-3 rounded-xl space-y-1">
                  <span className="text-ink-muted">Organization Name</span>
                  <p className="font-bold text-ink-primary">{orgProf.organizationName || 'Not provided'}</p>
                </div>
                <div className="bg-surface-subtle/60 p-3 rounded-xl space-y-1">
                  <span className="text-ink-muted">Verification Status</span>
                  <p className="font-bold text-amber-600">{orgProf.verificationStatus || 'PENDING'}</p>
                </div>
                <div className="bg-surface-subtle/60 p-3 rounded-xl space-y-1 sm:col-span-2">
                  <span className="text-ink-muted">Organization Description</span>
                  <p className="text-ink-secondary">{orgProf.description || 'Not provided'}</p>
                </div>
              </div>
            </Card>
          )}

          {user.role === 'COACH' && coachProf && (
            <Card title="Coach Professional Profile">
              <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 text-xs">
                <div className="bg-surface-subtle/60 p-3 rounded-xl space-y-1">
                  <span className="text-ink-muted">Specialization</span>
                  <p className="font-bold text-ink-primary">{coachProf.specialization || 'Not provided'}</p>
                </div>
                <div className="bg-surface-subtle/60 p-3 rounded-xl space-y-1">
                  <span className="text-ink-muted">Experience (Years)</span>
                  <p className="font-bold text-ink-primary">{coachProf.experienceYears || 0} Years</p>
                </div>
                <div className="bg-surface-subtle/60 p-3 rounded-xl space-y-1">
                  <span className="text-ink-muted">Average Rating</span>
                  <p className="font-bold text-amber-600">★ {coachProf.ratingAverage || 0.0}</p>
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
                    <div key={t.id} className="p-2.5 bg-surface-subtle/60 rounded-lg flex items-center justify-between">
                      <div>
                        <div className="font-semibold text-ink-primary">{t.name}</div>
                        <div className="text-[10px] text-ink-muted">{t.city}, {t.state}</div>
                      </div>
                      <Badge variant="info">Team</Badge>
                    </div>
                  ))}
                </div>
              ) : (
                <p className="text-xs text-ink-muted">Not provided (No teams created yet)</p>
              )}
            </Card>

            <Card title="Tournaments & Leagues">
              {user.tournaments && user.tournaments.length > 0 ? (
                <div className="space-y-2 text-xs">
                  {user.tournaments.map((tour) => (
                    <div key={tour.id} className="p-2.5 bg-surface-subtle/60 rounded-lg flex items-center justify-between">
                      <div>
                        <div className="font-semibold text-ink-primary">{tour.name}</div>
                        <div className="text-[10px] text-ink-muted">{tour.status}</div>
                      </div>
                      <Badge variant="warning">Tournament</Badge>
                    </div>
                  ))}
                </div>
              ) : (
                <p className="text-xs text-ink-muted">Not provided (No tournaments organized yet)</p>
              )}
            </Card>
          </div>

          {/* Achievements & Statistics */}
          {playerProf?.statistics && playerProf.statistics.length > 0 && (
            <Card title="Player Performance Statistics">
              <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 text-xs">
                {playerProf.statistics.map((st: any) => (
                  <div key={st.id} className="p-3 bg-surface-subtle/60 rounded-xl space-y-1">
                    <span className="text-ink-muted">{st.sport?.name || 'Sport'}</span>
                    <div className="text-sm font-bold text-brand">{st.matchesPlayed} Matches</div>
                    <div className="text-[10px] text-ink-muted">Wins: {st.wins} • Losses: {st.losses}</div>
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
                  <div key={b.id} className="p-2.5 bg-surface-subtle/60 rounded-lg flex items-center justify-between">
                    <div>
                      <div className="font-semibold text-ink-primary">{b.title}</div>
                      <div className="text-[10px] text-ink-muted">{new Date(b.bookingDate).toLocaleDateString()}</div>
                    </div>
                    <div className="text-right">
                      <div className="font-bold text-brand">₹{b.amount}</div>
                      <Badge variant={b.status === 'CONFIRMED' ? 'success' : 'neutral'}>{b.status}</Badge>
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <p className="text-xs text-ink-muted">Not provided (No recent booking history)</p>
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

      {/* Wallet Adjustment Modal */}
      <Modal
        isOpen={walletModalOpen}
        onClose={() => {
          setWalletModalOpen(false);
          setWalletMsg(null);
        }}
        title={`Wallet Financial Adjustment • ${user.name}`}
      >
        <form onSubmit={handleWalletAdjust} className="space-y-4">
          {/* User & Balance Strip */}
          <div className="p-3.5 bg-surface-subtle/60 border border-line rounded-xl flex items-center justify-between">
            <div>
              <div className="font-semibold text-sm text-ink-primary">{user.name}</div>
              <div className="text-xs text-ink-muted">{user.email}</div>
            </div>
            <div className="text-right">
              <span className="text-[10px] text-ink-muted uppercase tracking-wider block">Current Balance</span>
              <span className="text-lg font-bold font-mono text-brand">
                ₹{(walletData?.balance ?? 0).toFixed(2)}
              </span>
            </div>
          </div>

          {walletMsg && (
            <div
              className={`p-3 rounded-lg text-xs flex items-center gap-2 ${
                walletMsg.type === 'success'
                  ? 'bg-emerald-500/10 text-brand border border-emerald-500/30'
                  : 'bg-rose-500/10 text-rose-600 border border-rose-500/30'
              }`}
            >
              {walletMsg.text}
            </div>
          )}

          {/* Type Selector: Credit vs Debit */}
          <div className="flex items-center justify-between">
            <h5 className="text-xs font-semibold text-ink-secondary flex items-center gap-1.5">
              <CreditCard className="w-4 h-4 text-accent" /> Admin Financial Adjustment
            </h5>
            <div className="flex items-center p-0.5 bg-surface-subtle/60 border border-line-strong/60 rounded-lg">
              <button
                type="button"
                onClick={() => setWalletAdjustType('CREDIT')}
                className={`px-3 py-1 rounded text-xs font-semibold transition-all ${
                  walletAdjustType === 'CREDIT'
                    ? 'bg-brand text-white shadow-sm'
                    : 'text-ink-muted hover:text-ink-primary'
                }`}
              >
                + Credit Money
              </button>
              <button
                type="button"
                onClick={() => setWalletAdjustType('DEBIT')}
                className={`px-3 py-1 rounded text-xs font-semibold transition-all ${
                  walletAdjustType === 'DEBIT'
                    ? 'bg-rose-600 text-white shadow-sm'
                    : 'text-ink-muted hover:text-ink-primary'
                }`}
              >
                - Debit Money
              </button>
            </div>
          </div>

          {/* Quick Presets */}
          <div className="space-y-1.5">
            <label className="text-[11px] font-semibold text-ink-muted">Quick Presets (INR)</label>
            <div className="flex flex-wrap gap-2">
              {[100, 250, 500, 1000, 2500, 5000].map((preset) => (
                <button
                  key={preset}
                  type="button"
                  onClick={() => setWalletAdjustAmount(preset.toString())}
                  className="px-2.5 py-1 bg-surface-subtle/60 hover:bg-surface-hover border border-line-strong rounded text-xs text-ink-secondary font-mono transition-colors"
                >
                  ₹{preset}
                </button>
              ))}
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div className="space-y-1.5">
              <label className="text-xs font-semibold text-ink-secondary">Adjustment Amount (₹)</label>
              <div className="relative">
                <span className="absolute left-3 top-2.5 text-ink-muted font-bold">₹</span>
                <input
                  type="number"
                  step="any"
                  min="1"
                  placeholder="Enter amount..."
                  value={walletAdjustAmount}
                  onChange={(e) => setWalletAdjustAmount(e.target.value)}
                  required
                  className="w-full bg-surface-subtle/60 border border-line-strong rounded-lg pl-8 pr-3 py-2 text-sm text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-blue-500"
                />
              </div>
            </div>

            <div className="space-y-1.5">
              <label className="text-xs font-semibold text-ink-secondary">Auditable Reason / Note</label>
              <input
                type="text"
                placeholder="e.g. Tournament reward, manual refund, adjustment..."
                value={walletAdjustReason}
                onChange={(e) => setWalletAdjustReason(e.target.value)}
                className="w-full bg-surface-subtle/60 border border-line-strong rounded-lg px-3 py-2 text-sm text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-blue-500"
              />
            </div>
          </div>

          <div className="flex items-center justify-between pt-2">
            <Button
              type="button"
              variant="ghost"
              size="sm"
              onClick={() => {
                setWalletModalOpen(false);
                navigate(`/wallets?search=${encodeURIComponent(user.email || user.id)}`);
              }}
              className="text-xs text-accent hover:text-blue-300"
            >
              <ExternalLink className="w-3.5 h-3.5 mr-1" /> Open in Full Finance Hub
            </Button>

            <Button
              type="submit"
              variant={walletAdjustType === 'CREDIT' ? 'primary' : 'danger'}
              size="sm"
              isLoading={walletAdjustSubmitting}
              className={walletAdjustType === 'CREDIT' ? 'bg-brand hover:bg-emerald-500 text-white' : ''}
            >
              {walletAdjustType === 'CREDIT' ? '+ Confirm Credit' : '- Confirm Debit'}
            </Button>
          </div>
        </form>
      </Modal>

      {/* Permanently Delete User Confirmation Dialog */}
      <ConfirmModal
        isOpen={deleteConfirmOpen}
        onClose={() => setDeleteConfirmOpen(false)}
        onConfirm={handleDeleteUser}
        title="Permanently Delete User Account"
        message={`Are you sure you want to permanently delete user "${user.name}" (${user.email})? All associated profiles, matches, and records will be permanently removed. This action cannot be undone.`}
        confirmText="Delete Account"
        confirmVariant="danger"
        isLoading={deleteLoading}
      />
    </div>
  );
};
