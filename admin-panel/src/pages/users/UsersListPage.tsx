import React, { useEffect, useState, useCallback } from 'react';
import { adminService } from '../../services/admin.service';
import { User, Role, UserStats } from '../../types/user';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { TableSkeleton } from '../../components/common/Skeleton';
import { EmptyState } from '../../components/common/EmptyState';
import { ConfirmModal } from '../../components/common/ConfirmModal';
import { MetricCard } from '../../components/charts/MetricCard';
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
} from 'lucide-react';
import { Link } from 'react-router-dom';

export const UsersListPage: React.FC = () => {
  const [users, setUsers] = useState<User[]>([]);
  const [stats, setStats] = useState<UserStats | null>(null);
  const [meta, setMeta] = useState({ page: 1, limit: 10, total: 0, totalPages: 1 });

  // Filters & Sorting State
  const [search, setSearch] = useState('');
  const [role, setRole] = useState<Role | ''>('');
  const [isActive, setIsActive] = useState<string>('');
  const [stateFilter, setStateFilter] = useState('');
  const [districtFilter, setDistrictFilter] = useState('');
  const [sortBy, setSortBy] = useState<'newest' | 'oldest' | 'name-asc' | 'name-desc' | 'role'>('newest');

  const [loading, setLoading] = useState(true);
  const [statsLoading, setStatsLoading] = useState(true);

  // Modal Action State
  const [targetUser, setTargetUser] = useState<User | null>(null);
  const [confirmOpen, setConfirmOpen] = useState(false);
  const [deleteConfirmOpen, setDeleteConfirmOpen] = useState(false);
  const [actionLoading, setActionLoading] = useState(false);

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
    setLoading(true);
    try {
      const activeParam = isActive === '' ? undefined : isActive === 'true';
      const roleParam = role === '' ? undefined : (role as Role);
      const res = await adminService.getUsers({
        search: search.trim() || undefined,
        role: roleParam,
        isActive: activeParam,
        state: stateFilter.trim() || undefined,
        district: districtFilter.trim() || undefined,
        sortBy,
        page: meta.page,
        limit: meta.limit,
      });
      setUsers(Array.isArray(res.data) ? res.data : []);
      setMeta(res.meta || { page: 1, limit: meta.limit, total: 0, totalPages: 1 });
    } catch (err) {
      console.error('Failed to fetch users:', err);
    } finally {
      setLoading(false);
    }
  }, [meta.page, meta.limit, search, role, isActive, stateFilter, districtFilter, sortBy]);

  useEffect(() => {
    fetchStats();
  }, []);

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
    if (!targetUser) return;
    setActionLoading(true);
    try {
      await adminService.deleteUser(targetUser.id);
      setDeleteConfirmOpen(false);
      fetchUsers();
      fetchStats();
    } catch (err) {
      console.error('Failed to delete user:', err);
    } finally {
      setActionLoading(false);
      setTargetUser(null);
    }
  };

  return (
    <div className="space-y-6">
      {/* Top Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-slate-100 flex items-center gap-2">
            <UsersIcon className="w-5 h-5 text-blue-500" /> Users / Customers Management
          </h2>
          <p className="text-xs text-slate-400 mt-1">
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
          icon={<ActiveIcon className="w-4 h-4 text-emerald-400" />}
          subtitle="Operational"
        />
        <MetricCard
          title="New Today"
          value={stats ? `${stats.newUsersToday}` : '...'}
          icon={<NewIcon className="w-4 h-4 text-blue-400" />}
          subtitle="Joined today"
        />
        <MetricCard
          title="This Month"
          value={stats ? `${stats.newUsersThisMonth}` : '...'}
          icon={<Clock className="w-4 h-4 text-purple-400" />}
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
          icon={<UsersIcon className="w-4 h-4 text-amber-400" />}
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
          icon={<ShieldAlert className="w-4 h-4 text-rose-400" />}
          subtitle="Pending verify"
        />
      </div>

      {/* Advanced Filters & Multi-field Search Card */}
      <Card>
        <form onSubmit={handleSearchSubmit} className="space-y-3">
          <div className="flex flex-col md:flex-row gap-3">
            {/* Search Input */}
            <div className="flex-1 relative">
              <Search className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                type="text"
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="Search by Name, Email, Mobile, User ID, State, or District..."
                className="w-full bg-slate-950 border border-slate-800 rounded-lg py-2 pl-10 pr-10 text-xs text-slate-200 placeholder-slate-500 focus:outline-none focus:border-blue-500"
              />
              {search && (
                <button
                  type="button"
                  onClick={() => setSearch('')}
                  className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-500 hover:text-slate-300"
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
                className="bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200 focus:outline-none focus:border-blue-500"
              >
                <option value="">All Roles</option>
                <option value="PLAYER">PLAYER</option>
                <option value="ORGANIZER">ORGANIZER</option>
                <option value="COACH">COACH</option>
                <option value="ADMIN">ADMIN</option>
              </select>

              <select
                value={isActive}
                onChange={(e) => {
                  setIsActive(e.target.value);
                  setMeta((prev) => ({ ...prev, page: 1 }));
                }}
                className="bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200 focus:outline-none focus:border-blue-500"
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
                className="w-28 bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200 placeholder-slate-500 focus:outline-none focus:border-blue-500"
              />

              <input
                type="text"
                value={districtFilter}
                onChange={(e) => setDistrictFilter(e.target.value)}
                placeholder="Filter District..."
                className="w-28 bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200 placeholder-slate-500 focus:outline-none focus:border-blue-500"
              />

              <select
                value={sortBy}
                onChange={(e) => setSortBy(e.target.value as any)}
                className="bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200 focus:outline-none focus:border-blue-500"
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
              <table className="w-full text-left text-xs text-slate-300">
                <thead className="bg-slate-950/60 text-slate-400 uppercase tracking-wider text-[10px]">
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
                <tbody className="divide-y divide-slate-800/60">
                  {users.map((u) => (
                    <tr key={u.id} className="hover:bg-slate-800/40 transition-colors">
                      <td className="py-3 px-4">
                        <div className="font-bold text-slate-100">{u.name}</div>
                        <div className="text-[10px] text-slate-500 font-mono">ID: {u.id.slice(0, 8)}...</div>
                      </td>
                      <td className="py-3 px-4 text-slate-300">
                        <div>{u.email}</div>
                        <div className="text-[10px] text-slate-400">{u.mobile || 'No mobile'}</div>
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
                      <td className="py-3 px-4 text-slate-300">
                        <div className="flex items-center gap-1">
                          <MapPin className="w-3 h-3 text-slate-500" />
                          <span>{u.state || 'Not provided'}</span>
                        </div>
                      </td>
                      <td className="py-3 px-4 text-slate-300">
                        <span>{u.district || 'Not provided'}</span>
                      </td>
                      <td className="py-3 px-4">
                        <Badge variant={u.isActive ? 'success' : 'danger'}>
                          {u.isActive ? 'Active' : 'Deactivated'}
                        </Badge>
                      </td>
                      <td className="py-3 px-4 text-slate-400">
                        {new Date(u.createdAt).toLocaleDateString()}
                      </td>
                      <td className="py-3 px-4 text-right space-x-2">
                        <Link to={`/users/${u.id}`}>
                          <Button variant="ghost" size="sm" title="View Complete Customer Profile">
                            <Eye className="w-3.5 h-3.5 text-blue-400" />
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
                            <UserX className="w-3.5 h-3.5 text-amber-400" />
                          ) : (
                            <UserCheck className="w-3.5 h-3.5 text-emerald-400" />
                          )}
                        </Button>
                        <Button
                          variant="ghost"
                          size="sm"
                          title="Delete User Permanently"
                          onClick={() => {
                            setTargetUser(u);
                            setDeleteConfirmOpen(true);
                          }}
                        >
                          <Trash2 className="w-3.5 h-3.5 text-rose-500 hover:text-rose-400" />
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
                <div key={u.id} className="p-4 bg-slate-950 border border-slate-800 rounded-xl space-y-3">
                  <div className="flex items-start justify-between">
                    <div>
                      <h3 className="font-bold text-sm text-slate-100">{u.name}</h3>
                      <p className="text-[11px] text-slate-400">{u.email}</p>
                      {u.mobile && <p className="text-[11px] text-slate-400">{u.mobile}</p>}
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

                  <div className="flex flex-wrap items-center gap-2 text-xs text-slate-400 border-t border-b border-slate-900 py-2">
                    <div className="flex items-center gap-1">
                      <MapPin className="w-3 h-3 text-blue-400" />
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
                    <span className="text-slate-500">
                      Joined: {new Date(u.createdAt).toLocaleDateString()}
                    </span>
                    <div className="flex items-center gap-2">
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
                        onClick={() => {
                          setTargetUser(u);
                          setDeleteConfirmOpen(true);
                        }}
                      >
                        <Trash2 className="w-3.5 h-3.5 text-rose-500" />
                      </Button>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </>
        )}

        {/* Pagination Controls */}
        <div className="flex flex-col sm:flex-row items-center justify-between gap-3 mt-4 pt-4 border-t border-slate-800 text-xs text-slate-400">
          <div className="flex items-center gap-3">
            <span>
              Page {meta.page} of {meta.totalPages} ({meta.total} total records)
            </span>
            <select
              value={meta.limit}
              onChange={(e) => setMeta((prev) => ({ ...prev, limit: parseInt(e.target.value, 10), page: 1 }))}
              className="bg-slate-950 border border-slate-800 rounded px-2 py-1 text-xs text-slate-300"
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

      {/* Delete User Confirmation Dialog */}
      <ConfirmModal
        isOpen={deleteConfirmOpen}
        onClose={() => setDeleteConfirmOpen(false)}
        onConfirm={handleDeleteUser}
        title="Delete User Account Permanently"
        message={`Are you sure you want to permanently delete user "${targetUser?.name}" (${targetUser?.email})? All associated MySQL records and profiles will be removed. This action cannot be undone.`}
        confirmText="Delete User"
        confirmVariant="danger"
        isLoading={actionLoading}
      />
    </div>
  );
};
