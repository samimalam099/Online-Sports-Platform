import React, { useEffect, useState } from 'react';
import { adminService } from '../../services/admin.service';
import { User, Role } from '../../types/user';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { TableSkeleton } from '../../components/common/Skeleton';
import { EmptyState } from '../../components/common/EmptyState';
import { ConfirmModal } from '../../components/common/ConfirmModal';
import { Search, ShieldAlert, Eye, UserCheck, UserX, Trash2 } from 'lucide-react';
import { Link } from 'react-router-dom';

export const UsersListPage: React.FC = () => {
  const [users, setUsers] = useState<User[]>([]);
  const [meta, setMeta] = useState({ page: 1, limit: 10, total: 0, totalPages: 1 });
  const [search, setSearch] = useState('');
  const [role, setRole] = useState<Role | ''>('');
  const [isActive, setIsActive] = useState<string>('');
  const [loading, setLoading] = useState(true);

  // Modal State
  const [targetUser, setTargetUser] = useState<User | null>(null);
  const [confirmOpen, setConfirmOpen] = useState(false);
  const [deleteConfirmOpen, setDeleteConfirmOpen] = useState(false);
  const [actionLoading, setActionLoading] = useState(false);

  const fetchUsers = async () => {
    setLoading(true);
    try {
      const activeParam = isActive === '' ? undefined : isActive === 'true';
      const roleParam = role === '' ? undefined : (role as Role);
      const res = await adminService.getUsers({
        search,
        role: roleParam,
        isActive: activeParam,
        page: meta.page,
        limit: meta.limit,
      });
      setUsers(Array.isArray(res.data) ? res.data : []);
      setMeta(res.meta || { page: 1, limit: 20, total: 0, totalPages: 1 });
    } catch (err) {
      console.error('Failed to fetch users:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchUsers();
  }, [meta.page, role, isActive]);

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setMeta((prev) => ({ ...prev, page: 1 }));
    fetchUsers();
  };

  const handleToggleStatus = async () => {
    if (!targetUser) return;
    setActionLoading(true);
    try {
      await adminService.updateUserStatus(targetUser.id, !targetUser.isActive);
      setConfirmOpen(false);
      fetchUsers();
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
    } catch (err) {
      console.error('Failed to delete user:', err);
    } finally {
      setActionLoading(false);
      setTargetUser(null);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-slate-100">User Management</h2>
          <p className="text-xs text-slate-400 mt-1">Audit, inspect profiles, and manage system accounts.</p>
        </div>
      </div>

      {/* Filters & Search Header */}
      <Card>
        <form onSubmit={handleSearchSubmit} className="grid grid-cols-1 sm:grid-cols-4 gap-4">
          <div className="sm:col-span-2 relative">
            <Search className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
            <input
              type="text"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search by name, email, or mobile..."
              className="w-full bg-slate-950 border border-slate-800 rounded-lg py-2 pl-10 pr-4 text-xs text-slate-200 placeholder-slate-500 focus:outline-none focus:border-blue-500"
            />
          </div>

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
        </form>
      </Card>

      {/* Users Table */}
      <Card title={`All System Users (${meta.total})`}>
        {loading ? (
          <TableSkeleton />
        ) : users.length === 0 ? (
          <EmptyState title="No users found" description="Try adjusting search or role filters." />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs text-slate-300">
              <thead className="bg-slate-950/60 text-slate-400 uppercase tracking-wider text-[10px]">
                <tr>
                  <th className="py-3 px-4">User</th>
                  <th className="py-3 px-4">Contact</th>
                  <th className="py-3 px-4">Role</th>
                  <th className="py-3 px-4">Account Status</th>
                  <th className="py-3 px-4">Created Date</th>
                  <th className="py-3 px-4 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60">
                {users.map((u) => (
                  <tr key={u.id} className="hover:bg-slate-800/40">
                    <td className="py-3 px-4 font-semibold text-slate-100">{u.name}</td>
                    <td className="py-3 px-4 text-slate-400">
                      <div>{u.email}</div>
                      {u.mobile && <div className="text-[10px] text-slate-500">{u.mobile}</div>}
                    </td>
                    <td className="py-3 px-4">
                      <Badge variant={u.role === 'ADMIN' ? 'danger' : u.role === 'COACH' ? 'info' : u.role === 'ORGANIZER' ? 'warning' : 'neutral'}>
                        {u.role}
                      </Badge>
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
                        <Button variant="ghost" size="sm">
                          <Eye className="w-3.5 h-3.5" />
                        </Button>
                      </Link>
                      <Button
                        variant={u.isActive ? 'outline' : 'secondary'}
                        size="sm"
                        title={u.isActive ? 'Deactivate User' : 'Activate User'}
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
        )}

        {/* Pagination Controls */}
        <div className="flex items-center justify-between mt-4 pt-4 border-t border-slate-800 text-xs text-slate-400">
          <div>
            Page {meta.page} of {meta.totalPages} ({meta.total} records)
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
        message={`Are you sure you want to ${targetUser?.isActive ? 'deactivate' : 'activate'} ${targetUser?.name}?`}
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
        message={`Are you sure you want to permanently delete "${targetUser?.name}" (${targetUser?.email})? All associated data and profiles will be removed. This action cannot be undone.`}
        confirmText="Delete User"
        confirmVariant="danger"
        isLoading={actionLoading}
      />
    </div>
  );
};
