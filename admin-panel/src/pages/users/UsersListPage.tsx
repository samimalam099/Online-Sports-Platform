import React, { useEffect, useState, useCallback, useRef } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import { useDebouncedValue } from '../../hooks/useDebouncedValue';
import { adminService } from '../../services/admin.service';
import { walletService } from '../../services/wallet.service';
import { User, Role, UserStats } from '../../types/user';
import { UserWalletItem } from '../../types/wallet';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { TableSkeleton } from '../../components/common/Skeleton';
import { EmptyState } from '../../components/common/EmptyState';
import { ConfirmModal } from '../../components/common/ConfirmModal';
import { Modal } from '../../components/common/Modal';
import { MetricCard } from '../../components/charts/MetricCard';
import { useToast } from '../../context/ToastContext';
import {
  Search,
  Eye,
  UserCheck,
  UserX,
  Trash2,
  Users as UsersIcon,
  UserCheck as ActiveIcon,
  UserPlus as NewIcon,
  ShieldAlert,
  Clock,
  MapPin,
  X,
  RotateCw,
  Filter,
  Wallet,
  CreditCard,
  ArrowDownLeft,
  ArrowUpRight,
  CheckCircle2,
  ExternalLink,
} from 'lucide-react';

export const UsersListPage: React.FC = () => {
  const navigate = useNavigate();
  const { toast } = useToast();
  const [searchParams] = useSearchParams();
  const requestedRole = searchParams.get('role');
  const [users, setUsers] = useState<User[]>([]);
  const [stats, setStats] = useState<UserStats | null>(null);
  const [meta, setMeta] = useState({ page: 1, limit: 10, total: 0, totalPages: 1 });

  // Filters & Sorting State
  const [search, setSearch] = useState(searchParams.get('search') || '');
  const debouncedSearch = useDebouncedValue(search, 300);
  const usersReqIdRef = useRef(0);
  const [role, setRole] = useState<Role | ''>(
    requestedRole && ['PLAYER', 'ORGANIZER', 'COACH', 'GROUND_OWNER', 'ADMIN'].includes(requestedRole)
      ? requestedRole as Role
      : '',
  );
  const [isActive, setIsActive] = useState<string>('');
  const [stateFilter, setStateFilter] = useState('');
  const [districtFilter, setDistrictFilter] = useState('');
  const [sortBy, setSortBy] = useState<'newest' | 'oldest' | 'name-asc' | 'name-desc' | 'role'>('newest');

  const [loading, setLoading] = useState(true);
  const [statsLoading, setStatsLoading] = useState(true);

  // Modal Action State
  const [targetUser, setTargetUser] = useState<User | null>(null);
  const [confirmOpen, setConfirmOpen] = useState(false);
  const [actionLoading, setActionLoading] = useState(false);

  // Delete Action State
  const [deleteTargetUser, setDeleteTargetUser] = useState<User | null>(null);
  const [deleteConfirmOpen, setDeleteConfirmOpen] = useState(false);
  const [deleteLoading, setDeleteLoading] = useState(false);

  // Wallet Quick Control State
  const [walletTargetUser, setWalletTargetUser] = useState<User | null>(null);
  const [walletModalOpen, setWalletModalOpen] = useState(false);
  const [userWalletData, setUserWalletData] = useState<UserWalletItem | null>(null);
  const [walletLoading, setWalletLoading] = useState(false);
  const [walletAdjustType, setWalletAdjustType] = useState<'CREDIT' | 'DEBIT'>('CREDIT');
  const [walletAdjustAmount, setWalletAdjustAmount] = useState('');
  const [walletAdjustReason, setWalletAdjustReason] = useState('');
  const [walletAdjustSubmitting, setWalletAdjustSubmitting] = useState(false);
  const [walletSuccessMessage, setWalletSuccessMessage] = useState('');

  const handleOpenWallet = async (u: User) => {
    setWalletTargetUser(u);
    setWalletModalOpen(true);
    setWalletLoading(true);
    setWalletSuccessMessage('');
    setWalletAdjustAmount('');
    setWalletAdjustReason('');
    try {
      const res = await walletService.getWallets({ search: u.id, limit: 1 });
      const item = res.items.find((w) => w.userId === u.id) || res.items[0] || null;
      setUserWalletData(item);
    } catch (e) {
      console.error('Failed to load wallet for user:', e);
    } finally {
      setWalletLoading(false);
    }
  };

  const handleAdjustWallet = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!walletTargetUser) return;
    const amountNum = parseFloat(walletAdjustAmount);
    if (!amountNum || amountNum <= 0) {
      toast.error('Please enter a valid amount greater than ₹0');
      return;
    }
    setWalletAdjustSubmitting(true);
    try {
      await walletService.adjustBalance({
        userId: walletTargetUser.id,
        amount: amountNum,
        type: walletAdjustType,
        reason: walletAdjustReason || `Admin manual adjustment (${walletAdjustType})`,
      });
      setWalletSuccessMessage(`Successfully ${walletAdjustType === 'CREDIT' ? 'credited' : 'debited'} ₹${amountNum.toFixed(2)}!`);
      setWalletAdjustAmount('');
      setWalletAdjustReason('');
      const res = await walletService.getWallets({ search: walletTargetUser.id, limit: 1 });
      const item = res.items.find((w) => w.userId === walletTargetUser.id) || res.items[0] || null;
      setUserWalletData(item);
    } catch (err: any) {
      toast.error(`Adjustment failed: ${err.message || 'Unknown error'}`);
    } finally {
      setWalletAdjustSubmitting(false);
    }
  };

  const fetchStats = async () => {
    setStatsLoading(true);
    try {
      const data = await adminService.getUserStats();
      setStats(data);
    } catch (err) {
      console.error('Failed to fetch user stats:', err);
    } finally {
      setStatsLoading(false);
    }
  };

  const fetchUsers = useCallback(async () => {
    const reqId = ++usersReqIdRef.current;
    setLoading(true);
    try {
      const activeParam = isActive === '' ? undefined : isActive === 'true';
      const roleParam = role === '' ? undefined : (role as Role);
      const res = await adminService.getUsers({
        search: debouncedSearch.trim() || undefined,
        role: roleParam,
        isActive: activeParam,
        state: stateFilter.trim() || undefined,
        district: districtFilter.trim() || undefined,
        sortBy,
        page: meta.page,
        limit: meta.limit,
      });
      if (reqId !== usersReqIdRef.current) return;
      setUsers(Array.isArray(res.data) ? res.data : []);
      setMeta(res.meta || { page: 1, limit: meta.limit, total: 0, totalPages: 1 });
    } catch (err) {
      if (reqId !== usersReqIdRef.current) return;
      console.error('Failed to fetch users:', err);
    } finally {
      if (reqId === usersReqIdRef.current) {
        setLoading(false);
      }
    }
  }, [meta.page, meta.limit, debouncedSearch, role, isActive, stateFilter, districtFilter, sortBy]);

  useEffect(() => {
    fetchStats();
  }, []);

  useEffect(() => {
    const validRole = requestedRole && ['PLAYER', 'ORGANIZER', 'COACH', 'GROUND_OWNER', 'ADMIN'].includes(requestedRole)
      ? requestedRole as Role
      : '';
    setRole(validRole);
    setMeta((prev) => ({ ...prev, page: 1 }));
  }, [requestedRole]);

  useEffect(() => {
    fetchUsers();
  }, [fetchUsers]);

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setMeta((prev) => ({ ...prev, page: 1 }));
    fetchUsers();
  };

  const handleResetFilters = () => {
    setSearch('');
    setRole('');
    setIsActive('');
    setStateFilter('');
    setDistrictFilter('');
    setSortBy('newest');
    setMeta((prev) => ({ ...prev, page: 1 }));
  };

  const handleToggleStatus = async () => {
    if (!targetUser) return;
    setActionLoading(true);
    try {
      await adminService.updateUserStatus(targetUser.id, !targetUser.isActive);
      setConfirmOpen(false);
      fetchUsers();
      fetchStats();
    } catch (err) {
      console.error('Failed to update status:', err);
    } finally {
      setActionLoading(false);
      setTargetUser(null);
    }
  };

  const handleDeleteUser = async () => {
    if (!deleteTargetUser) return;
    setDeleteLoading(true);
    try {
      await adminService.deleteUser(deleteTargetUser.id);
      setDeleteConfirmOpen(false);
      setDeleteTargetUser(null);
      await fetchUsers();
      await fetchStats();
    } catch (err) {
      console.error('Failed to delete user:', err);
    } finally {
      setDeleteLoading(false);
    }
  };



  return (
    <div className="space-y-6">
      {/* Top Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-ink-primary flex items-center gap-2">
            <UsersIcon className="w-5 h-5 text-accent" /> Users / Customers Management
          </h2>
          <p className="text-xs text-ink-muted mt-1">
            Real-time inspection, location auditing, profile management, and account control for all registered users.
          </p>
        </div>
        <Button
          variant="outline"
          size="sm"
          onClick={() => {
            fetchStats();
            fetchUsers();
          }}
          className="flex items-center gap-1.5"
        >
          <RotateCw className={`w-3.5 h-3.5 ${loading || statsLoading ? 'animate-spin' : ''}`} /> Refresh Data
        </Button>
      </div>

      {/* Summary Statistics Cards */}
      <div className="grid grid-cols-2 sm:grid-cols-4 lg:grid-cols-8 gap-3">
        <MetricCard
          title="Total Users"
          value={stats ? `${stats.totalUsers}` : '...'}
          icon={<UsersIcon className="w-4 h-4" />}
          subtitle="Registered accounts"
        />
        <MetricCard
          title="Active Users"
          value={stats ? `${stats.activeUsers}` : '...'}
          icon={<ActiveIcon className="w-4 h-4 text-brand" />}
          subtitle="Operational"
        />
        <MetricCard
          title="New Today"
          value={stats ? `${stats.newUsersToday}` : '...'}
          icon={<NewIcon className="w-4 h-4 text-accent" />}
          subtitle="Joined today"
        />
        <MetricCard
          title="This Month"
          value={stats ? `${stats.newUsersThisMonth}` : '...'}
          icon={<Clock className="w-4 h-4 text-purple-600" />}
          subtitle="Recent registrations"
        />
        <MetricCard
          title="Players"
          value={stats ? `${stats.totalPlayers}` : '...'}
          icon={<UsersIcon className="w-4 h-4 text-cyan-400" />}
          subtitle="Player role"
        />
        <MetricCard
          title="Organizers"
          value={stats ? `${stats.totalOrganizers}` : '...'}
          icon={<UsersIcon className="w-4 h-4 text-amber-600" />}
          subtitle="Organizer role"
        />
        <MetricCard
          title="Coaches"
          value={stats ? `${stats.totalCoaches}` : '...'}
          icon={<UsersIcon className="w-4 h-4 text-indigo-400" />}
          subtitle="Coach role"
        />
        <MetricCard
          title="Unverified"
          value={stats ? `${stats.pendingAccounts}` : '...'}
          icon={<ShieldAlert className="w-4 h-4 text-rose-600" />}
          subtitle="Pending verify"
        />
      </div>

      {/* Advanced Filters & Multi-field Search Card */}
      <Card>
        <form onSubmit={handleSearchSubmit} className="space-y-3">
          <div className="flex flex-col md:flex-row gap-3">
            {/* Search Input */}
            <div className="flex-1 relative">
              <Search className="w-4 h-4 text-ink-muted absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                type="text"
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="Search by Name, Email, Mobile, User ID, State, or District..."
                className="w-full bg-surface-subtle/60 border border-line rounded-lg py-2 pl-10 pr-10 text-xs text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-blue-500"
              />
              {search && (
                <button
                  type="button"
                  onClick={() => setSearch('')}
                  className="absolute right-3 top-1/2 -translate-y-1/2 text-ink-muted hover:text-ink-secondary"
                >
                  <X className="w-3.5 h-3.5" />
                </button>
              )}
            </div>

            {/* Filter Controls Row */}
            <div className="flex flex-wrap items-center gap-2">
              <select
                value={role}
                onChange={(e) => {
                  setRole(e.target.value as Role | '');
                  setMeta((prev) => ({ ...prev, page: 1 }));
                }}
                className="bg-surface-subtle/60 border border-line rounded-lg px-3 py-2 text-xs text-ink-primary focus:outline-none focus:border-blue-500"
              >
                <option value="">All Roles</option>
                <option value="PLAYER">PLAYER</option>
                <option value="ORGANIZER">ORGANIZER</option>
                <option value="COACH">COACH</option>
                <option value="GROUND_OWNER">GROUND_OWNER</option>
                <option value="ADMIN">ADMIN</option>
              </select>

              <select
                value={isActive}
                onChange={(e) => {
                  setIsActive(e.target.value);
                  setMeta((prev) => ({ ...prev, page: 1 }));
                }}
                className="bg-surface-subtle/60 border border-line rounded-lg px-3 py-2 text-xs text-ink-primary focus:outline-none focus:border-blue-500"
              >
                <option value="">All Statuses</option>
                <option value="true">Active</option>
                <option value="false">Deactivated</option>
              </select>

              <input
                type="text"
                value={stateFilter}
                onChange={(e) => setStateFilter(e.target.value)}
                placeholder="Filter State..."
                className="w-28 bg-surface-subtle/60 border border-line rounded-lg px-3 py-2 text-xs text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-blue-500"
              />

              <input
                type="text"
                value={districtFilter}
                onChange={(e) => setDistrictFilter(e.target.value)}
                placeholder="Filter District..."
                className="w-28 bg-surface-subtle/60 border border-line rounded-lg px-3 py-2 text-xs text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-blue-500"
              />

              <select
                value={sortBy}
                onChange={(e) => setSortBy(e.target.value as any)}
                className="bg-surface-subtle/60 border border-line rounded-lg px-3 py-2 text-xs text-ink-primary focus:outline-none focus:border-blue-500"
              >
                <option value="newest">Sort: Newest</option>
                <option value="oldest">Sort: Oldest</option>
                <option value="name-asc">Sort: Name A-Z</option>
                <option value="name-desc">Sort: Name Z-A</option>
                <option value="role">Sort: Role</option>
              </select>

              <Button type="submit" size="sm" variant="primary">
                Search
              </Button>

              {(search || role || isActive || stateFilter || districtFilter || sortBy !== 'newest') && (
                <Button type="button" size="sm" variant="ghost" onClick={handleResetFilters}>
                  Clear Filters
                </Button>
              )}
            </div>
          </div>
        </form>
      </Card>

      {/* Main Customers List */}
      <Card title={`Registered Customer Records (${meta.total})`}>
        {loading ? (
          <TableSkeleton />
        ) : users.length === 0 ? (
          <EmptyState
            title="No registered users found"
            description="No user records match your search or filter criteria. Try adjusting your search query or reset filters."
          />
        ) : (
          <>
            {/* Desktop Table View */}
            <div className="hidden md:block overflow-x-auto">
              <table className="w-full text-left text-xs text-ink-secondary">
                <thead className="bg-surface-subtle/60 text-ink-muted uppercase tracking-wider text-[10px]">
                  <tr>
                    <th className="py-3 px-4">User Details</th>
                    <th className="py-3 px-4">Contact</th>
                    <th className="py-3 px-4">Role</th>
                    <th className="py-3 px-4">State</th>
                    <th className="py-3 px-4">District / City</th>
                    <th className="py-3 px-4">Status</th>
                    <th className="py-3 px-4">Registered Date</th>
                    <th className="py-3 px-4 text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-line">
                  {users.map((u) => (
                    <tr key={u.id} className="hover:bg-surface-subtle/60 transition-colors">
                      <td className="py-3 px-4">
                        <div className="font-bold text-ink-primary">{u.name}</div>
                        <div className="text-[10px] text-ink-muted font-mono">ID: {u.id.slice(0, 8)}...</div>
                      </td>
                      <td className="py-3 px-4 text-ink-secondary">
                        <div>{u.email}</div>
                        <div className="text-[10px] text-ink-muted">{u.mobile || 'No mobile'}</div>
                      </td>
                      <td className="py-3 px-4">
                        <Badge
                          variant={
                            u.role === 'ADMIN'
                              ? 'danger'
                              : u.role === 'COACH'
                              ? 'info'
                              : u.role === 'ORGANIZER'
                              ? 'warning'
                              : 'neutral'
                          }
                        >
                          {u.role}
                        </Badge>
                      </td>
                      <td className="py-3 px-4 text-ink-secondary">
                        <div className="flex items-center gap-1">
                          <MapPin className="w-3 h-3 text-ink-muted" />
                          <span>{u.state || 'Not provided'}</span>
                        </div>
                      </td>
                      <td className="py-3 px-4 text-ink-secondary">
                        <span>{u.district || 'Not provided'}</span>
                      </td>
                      <td className="py-3 px-4">
                        <Badge variant={u.isActive ? 'success' : 'danger'}>
                          {u.isActive ? 'Active' : 'Deactivated'}
                        </Badge>
                      </td>
                      <td className="py-3 px-4 text-ink-muted">
                        {new Date(u.createdAt).toLocaleDateString()}
                      </td>
                      <td className="py-3 px-4 text-right space-x-2">
                        <Button
                          variant="ghost"
                          size="sm"
                          title="Manage User Wallet & Financial Balance"
                          onClick={() => handleOpenWallet(u)}
                        >
                          <Wallet className="w-3.5 h-3.5 text-brand" />
                        </Button>
                        <Link to={`/users/${u.id}`}>
                          <Button variant="ghost" size="sm" title="View Complete Customer Profile">
                            <Eye className="w-3.5 h-3.5 text-accent" />
                          </Button>
                        </Link>
                        <Button
                          variant={u.isActive ? 'outline' : 'secondary'}
                          size="sm"
                          title={u.isActive ? 'Deactivate User Account' : 'Activate User Account'}
                          onClick={() => {
                            setTargetUser(u);
                            setConfirmOpen(true);
                          }}
                        >
                          {u.isActive ? (
                            <UserX className="w-3.5 h-3.5 text-amber-600" />
                          ) : (
                            <UserCheck className="w-3.5 h-3.5 text-brand" />
                          )}
                        </Button>
                        <Button
                          variant="ghost"
                          size="sm"
                          title="Permanently Delete User Account"
                          className="hover:bg-red-500/10 text-ink-muted hover:text-red-400"
                          onClick={() => {
                            setDeleteTargetUser(u);
                            setDeleteConfirmOpen(true);
                          }}
                        >
                          <Trash2 className="w-3.5 h-3.5 text-red-400" />
                        </Button>

                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            {/* Mobile / Tablet Responsive Cards View */}
            <div className="block md:hidden space-y-3">
              {users.map((u) => (
                <div key={u.id} className="p-4 bg-surface-subtle/60 border border-line rounded-xl space-y-3">
                  <div className="flex items-start justify-between">
                    <div>
                      <h3 className="font-bold text-sm text-ink-primary">{u.name}</h3>
                      <p className="text-[11px] text-ink-muted">{u.email}</p>
                      {u.mobile && <p className="text-[11px] text-ink-muted">{u.mobile}</p>}
                    </div>
                    <Badge
                      variant={
                        u.role === 'ADMIN'
                          ? 'danger'
                          : u.role === 'COACH'
                          ? 'info'
                          : u.role === 'ORGANIZER'
                          ? 'warning'
                          : 'neutral'
                      }
                    >
                      {u.role}
                    </Badge>
                  </div>

                  <div className="flex flex-wrap items-center gap-2 text-xs text-ink-muted border-t border-b border-slate-900 py-2">
                    <div className="flex items-center gap-1">
                      <MapPin className="w-3 h-3 text-accent" />
                      <span>
                        {u.district && u.district !== 'Not provided' ? `${u.district}, ` : ''}
                        {u.state || 'Not provided'}
                      </span>
                    </div>
                    <span>•</span>
                    <Badge variant={u.isActive ? 'success' : 'danger'}>
                      {u.isActive ? 'Active' : 'Deactivated'}
                    </Badge>
                  </div>

                  <div className="flex items-center justify-between text-xs pt-1">
                    <span className="text-ink-muted">
                      Joined: {new Date(u.createdAt).toLocaleDateString()}
                    </span>
                    <div className="flex items-center gap-2">
                      <Button
                        variant="outline"
                        size="sm"
                        onClick={() => handleOpenWallet(u)}
                        className="border-emerald-500/30 text-brand hover:bg-emerald-500/10"
                      >
                        <Wallet className="w-3.5 h-3.5 mr-1" /> Wallet
                      </Button>
                      <Link to={`/users/${u.id}`}>
                        <Button variant="outline" size="sm">
                          <Eye className="w-3.5 h-3.5 mr-1" /> View Details
                        </Button>
                      </Link>
                      <Button
                        variant={u.isActive ? 'outline' : 'secondary'}
                        size="sm"
                        onClick={() => {
                          setTargetUser(u);
                          setConfirmOpen(true);
                        }}
                      >
                        {u.isActive ? 'Deactivate' : 'Activate'}
                      </Button>
                      <Button
                        variant="ghost"
                        size="sm"
                        className="hover:bg-red-500/10 text-red-400"
                        title="Permanently Delete User"
                        onClick={() => {
                          setDeleteTargetUser(u);
                          setDeleteConfirmOpen(true);
                        }}
                      >
                        <Trash2 className="w-3.5 h-3.5" />
                      </Button>

                    </div>
                  </div>
                </div>
              ))}
            </div>
          </>
        )}

        {/* Pagination Controls */}
        <div className="flex flex-col sm:flex-row items-center justify-between gap-3 mt-4 pt-4 border-t border-line text-xs text-ink-muted">
          <div className="flex items-center gap-3">
            <span>
              Page {meta.page} of {meta.totalPages} ({meta.total} total records)
            </span>
            <select
              value={meta.limit}
              onChange={(e) => setMeta((prev) => ({ ...prev, limit: parseInt(e.target.value, 10), page: 1 }))}
              className="bg-surface-subtle/60 border border-line rounded px-2 py-1 text-xs text-ink-secondary"
            >
              <option value="10">10 per page</option>
              <option value="20">20 per page</option>
              <option value="50">50 per page</option>
              <option value="100">100 per page</option>
            </select>
          </div>
          <div className="flex gap-2">
            <Button
              variant="outline"
              size="sm"
              disabled={meta.page <= 1}
              onClick={() => setMeta((prev) => ({ ...prev, page: prev.page - 1 }))}
            >
              Previous
            </Button>
            <Button
              variant="outline"
              size="sm"
              disabled={meta.page >= meta.totalPages}
              onClick={() => setMeta((prev) => ({ ...prev, page: prev.page + 1 }))}
            >
              Next
            </Button>
          </div>
        </div>
      </Card>

      {/* Toggle Status Confirmation Dialog */}
      <ConfirmModal
        isOpen={confirmOpen}
        onClose={() => setConfirmOpen(false)}
        onConfirm={handleToggleStatus}
        title={targetUser?.isActive ? 'Deactivate User Account' : 'Activate User Account'}
        message={`Are you sure you want to ${
          targetUser?.isActive ? 'deactivate' : 'activate'
        } user "${targetUser?.name}" (${targetUser?.email})?`}
        confirmText={targetUser?.isActive ? 'Deactivate' : 'Activate'}
        confirmVariant={targetUser?.isActive ? 'danger' : 'primary'}
        isLoading={actionLoading}
      />

      {/* Permanently Delete User Confirmation Dialog */}
      <ConfirmModal
        isOpen={deleteConfirmOpen}
        onClose={() => setDeleteConfirmOpen(false)}
        onConfirm={handleDeleteUser}
        title="Permanently Delete User Account"
        message={`Are you sure you want to permanently delete user "${deleteTargetUser?.name}" (${deleteTargetUser?.email})? All associated profiles, activities, and data will be removed from the database. This action cannot be undone.`}
        confirmText="Delete Account"
        confirmVariant="danger"
        isLoading={deleteLoading}
      />

      {/* User Quick Wallet Control Modal */}
      <Modal
        isOpen={walletModalOpen}
        onClose={() => setWalletModalOpen(false)}
        title={`Wallet Control • ${walletTargetUser?.name || 'Customer'}`}
        maxWidth="lg"
      >
        <div className="space-y-5">
          {/* User Profile Pill */}
          <div className="flex items-center justify-between p-3 bg-surface-subtle/60 border border-line rounded-xl">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-full bg-emerald-500/20 text-brand font-bold flex items-center justify-center text-sm border border-emerald-500/30">
                {walletTargetUser?.name?.slice(0, 2).toUpperCase() || 'US'}
              </div>
              <div>
                <h4 className="font-bold text-sm text-ink-primary">{walletTargetUser?.name}</h4>
                <p className="text-xs text-ink-muted">{walletTargetUser?.email} {walletTargetUser?.mobile ? `• ${walletTargetUser.mobile}` : ''}</p>
              </div>
            </div>
            {walletTargetUser?.role && (
              <Badge variant={walletTargetUser.role === 'ADMIN' ? 'danger' : walletTargetUser.role === 'COACH' ? 'info' : walletTargetUser.role === 'ORGANIZER' ? 'warning' : 'neutral'}>
                {walletTargetUser.role}
              </Badge>
            )}
          </div>

          {/* Wallet Balance Summary Cards */}
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
            <div className="p-4 bg-surface-subtle/60 border border-emerald-500/30 rounded-xl relative overflow-hidden">
              <div className="absolute top-0 right-0 w-24 h-24 bg-emerald-500/5 rounded-full blur-xl pointer-events-none" />
              <p className="text-xs text-ink-muted font-medium">Available Balance</p>
              <h3 className="text-2xl font-black text-brand mt-1">
                {walletLoading ? '...' : `₹${Number(userWalletData?.balance || 0).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`}
              </h3>
              <p className="text-[10px] text-ink-muted mt-0.5">INR • Unrestricted Funds</p>
            </div>

            <div className="p-4 bg-surface-subtle/60 border border-line rounded-xl">
              <p className="text-xs text-ink-muted font-medium flex items-center gap-1">
                <ArrowDownLeft className="w-3.5 h-3.5 text-accent" /> Total Deposited
              </p>
              <h3 className="text-lg font-bold text-ink-primary mt-1">
                {walletLoading ? '...' : `₹${Number(userWalletData?.totalAdded || 0).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`}
              </h3>
              <p className="text-[10px] text-ink-muted mt-0.5">Lifetime Top-ups</p>
            </div>

            <div className="p-4 bg-surface-subtle/60 border border-line rounded-xl">
              <p className="text-xs text-ink-muted font-medium flex items-center gap-1">
                <ArrowUpRight className="w-3.5 h-3.5 text-amber-600" /> Total Spent
              </p>
              <h3 className="text-lg font-bold text-ink-primary mt-1">
                {walletLoading ? '...' : `₹${Number(userWalletData?.totalSpent || 0).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`}
              </h3>
              <p className="text-[10px] text-ink-muted mt-0.5">Bookings & Entries</p>
            </div>
          </div>

          {/* Success Banner */}
          {walletSuccessMessage && (
            <div className="p-3 bg-emerald-500/10 border border-emerald-500/30 rounded-xl text-xs text-brand flex items-center gap-2">
              <CheckCircle2 className="w-4 h-4 shrink-0" />
              <span>{walletSuccessMessage}</span>
            </div>
          )}

          {/* Adjustment Form */}
          <form onSubmit={handleAdjustWallet} className="p-4 bg-surface-subtle/60 border border-line rounded-xl space-y-4">
            <div className="flex items-center justify-between border-b border-line pb-3">
              <h5 className="text-xs font-bold uppercase tracking-wider text-ink-secondary flex items-center gap-1.5">
                <CreditCard className="w-4 h-4 text-accent" /> Admin Financial Adjustment
              </h5>
              <div className="flex items-center p-0.5 bg-surface border border-line-strong/60 rounded-lg">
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
                    className="px-2.5 py-1 bg-surface hover:bg-surface-hover border border-line-strong rounded text-xs text-ink-secondary font-mono transition-colors"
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
                    className="w-full bg-surface border border-line-strong rounded-lg pl-8 pr-3 py-2 text-sm text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-blue-500"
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
                  className="w-full bg-surface border border-line-strong rounded-lg px-3 py-2 text-sm text-ink-primary placeholder:text-ink-muted focus:outline-none focus:border-blue-500"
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
                  if (walletTargetUser?.email) {
                    navigate(`/wallets?search=${encodeURIComponent(walletTargetUser.email)}`);
                  }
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
        </div>
      </Modal>
    </div>
  );
};
