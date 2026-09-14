import React, { useEffect, useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { adminService } from '../../services/admin.service';
import { User, Role } from '../../types/user';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { Skeleton } from '../../components/common/Skeleton';
import { ConfirmModal } from '../../components/common/ConfirmModal';
import { Shield, ArrowLeft, Mail, Phone, Calendar, CheckCircle2, XCircle, Trash2 } from 'lucide-react';

export const UserDetailPage: React.FC = () => {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);
  const [updatingRole, setUpdatingRole] = useState(false);
  const [deleteConfirmOpen, setDeleteConfirmOpen] = useState(false);
  const [actionLoading, setActionLoading] = useState(false);

  useEffect(() => {
    if (id) {
      adminService
        .getUserById(id)
        .then((data) => setUser(data))
        .catch((err) => console.error(err))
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
      console.error(err);
    } finally {
      setUpdatingRole(false);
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

  if (loading) return <Skeleton className="h-64 w-full" />;

  if (!user) {
    return (
      <div className="p-8 text-center text-slate-400">
        User not found.
        <Button variant="outline" className="mt-4" onClick={() => navigate('/users')}>
          Back to Users List
        </Button>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between gap-3">
        <div className="flex items-center gap-3">
          <Button variant="outline" size="sm" onClick={() => navigate('/users')}>
            <ArrowLeft className="w-4 h-4 mr-1" /> Back
          </Button>
          <h2 className="text-xl font-bold text-slate-100">User Profile Inspection</h2>
        </div>
        <Button
          variant="danger"
          size="sm"
          onClick={() => setDeleteConfirmOpen(true)}
          className="flex items-center gap-1.5"
        >
          <Trash2 className="w-4 h-4" /> Delete User
        </Button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        {/* User Card */}
        <Card className="md:col-span-1 space-y-4">
          <div className="text-center pb-4 border-b border-slate-800">
            <div className="w-20 h-20 mx-auto rounded-full bg-blue-600/20 border border-blue-500/30 flex items-center justify-center text-blue-400 font-bold text-2xl mb-3">
              {user.name.slice(0, 2).toUpperCase()}
            </div>
            <h3 className="text-lg font-bold text-slate-100">{user.name}</h3>
            <div className="flex items-center justify-center gap-2 mt-2">
              <Badge variant={user.role === 'ADMIN' ? 'danger' : 'info'}>{user.role}</Badge>
              <Badge variant={user.isActive ? 'success' : 'danger'}>
                {user.isActive ? 'Active' : 'Deactivated'}
              </Badge>
            </div>
          </div>

          <div className="space-y-3 text-xs">
            <div className="flex items-center gap-2 text-slate-300">
              <Mail className="w-4 h-4 text-slate-500 shrink-0" />
              <span className="truncate">{user.email}</span>
            </div>
            <div className="flex items-center gap-2 text-slate-300">
              <Phone className="w-4 h-4 text-slate-500 shrink-0" />
              <span>{user.mobile || 'No mobile associated'}</span>
            </div>
            <div className="flex items-center gap-2 text-slate-300">
              <Calendar className="w-4 h-4 text-slate-500 shrink-0" />
              <span>Joined: {new Date(user.createdAt).toLocaleDateString()}</span>
            </div>
          </div>
        </Card>

        {/* Detailed Profiles & Role Override */}
        <div className="md:col-span-2 space-y-6">
          <Card title="Role Assignment">
            <p className="text-xs text-slate-400 mb-4">
              Modify global permissions for this user account.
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

          {/* Sub Profiles Info */}
          {user.playerProfile && (
            <Card title="Player Profile Data">
              <pre className="text-xs text-slate-300 bg-slate-950 p-4 rounded-xl overflow-x-auto">
                {JSON.stringify(user.playerProfile, null, 2)}
              </pre>
            </Card>
          )}

          {user.organizerProfile && (
            <Card title="Organizer Profile Data">
              <pre className="text-xs text-slate-300 bg-slate-950 p-4 rounded-xl overflow-x-auto">
                {JSON.stringify(user.organizerProfile, null, 2)}
              </pre>
            </Card>
          )}

          {user.coachProfile && (
            <Card title="Coach Profile Data">
              <pre className="text-xs text-slate-300 bg-slate-950 p-4 rounded-xl overflow-x-auto">
                {JSON.stringify(user.coachProfile, null, 2)}
              </pre>
            </Card>
          )}
        </div>
      </div>

      {/* Delete User Confirmation Dialog */}
      <ConfirmModal
        isOpen={deleteConfirmOpen}
        onClose={() => setDeleteConfirmOpen(false)}
        onConfirm={handleDeleteUser}
        title="Delete User Account Permanently"
        message={`Are you sure you want to permanently delete user "${user.name}" (${user.email})? All associated profile data will be permanently removed. This action cannot be undone.`}
        confirmText="Delete User"
        confirmVariant="danger"
        isLoading={actionLoading}
      />
    </div>
  );
};
