import React, { useState } from 'react';
import { adminService } from '../../services/admin.service';
import { useToast } from '../../context/ToastContext';
import { PageHeader } from '../../components/common/PageHeader';
import { Card } from '../../components/common/Card';
import { Button } from '../../components/common/Button';
import { Role } from '../../types/user';
import { Send, CheckCircle2 } from 'lucide-react';

export const NotificationsPage: React.FC = () => {
  const { toast } = useToast();
  const [title, setTitle] = useState('');
  const [message, setMessage] = useState('');
  const [targetRole, setTargetRole] = useState<Role | ''>('');
  const [sending, setSending] = useState(false);
  const [successMsg, setSuccessMsg] = useState<string | null>(null);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const handleBroadcast = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!title || !message) return;

    setSending(true);
    setSuccessMsg(null);
    setErrorMsg(null);
    try {
      await adminService.broadcastNotification({
        title,
        message,
        targetRole: targetRole || undefined,
      });
      const msg = 'Notification broadcast recorded & logged in Audit Trail.';
      setSuccessMsg(msg);
      toast.success(msg);
      setTitle('');
      setMessage('');
      setTargetRole('');
    } catch (err: any) {
      const msg = err.response?.data?.message || 'Failed to create the in-app announcement.';
      setErrorMsg(msg);
      toast.error(msg);
    } finally {
      setSending(false);
    }
  };

  return (
    <div className="space-y-4">
      <PageHeader
        title="Notifications"
        subtitle="Create in-app inbox announcements for users (recorded in Audit Trail)."
      />

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
        <Card title="Compose Announcement" className="lg:col-span-2">
          {successMsg && (
            <div className="mb-4 p-3 bg-emerald-500/10 border border-emerald-500/20 rounded-xl flex items-center gap-2 text-xs text-emerald-600 dark:text-emerald-400">
              <CheckCircle2 className="w-4 h-4 shrink-0" />
              <span>{successMsg}</span>
            </div>
          )}
          {errorMsg && (
            <div role="alert" className="mb-4 rounded-xl border border-rose-500/20 bg-rose-500/10 p-3 text-xs text-rose-600 dark:text-rose-400">
              {errorMsg}
            </div>
          )}

          <form onSubmit={handleBroadcast} className="space-y-3.5 text-xs">
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Target Audience</label>
              <select
                value={targetRole}
                onChange={(e) => setTargetRole(e.target.value as Role | '')}
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2.5 text-ink-primary outline-none focus:border-brand"
              >
                <option value="">All Users (Broadcast)</option>
                <option value="PLAYER">Players Only</option>
                <option value="ORGANIZER">Organizers Only</option>
                <option value="COACH">Coaches Only</option>
                <option value="GROUND_OWNER">Ground Owners Only</option>
              </select>
            </div>

            <div>
              <label className="block text-ink-secondary font-medium mb-1">Notification Title</label>
              <input
                type="text"
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                placeholder="e.g. Tournament Registration Opening"
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2.5 text-ink-primary outline-none focus:border-brand"
                required
              />
            </div>

            <div>
              <label className="block text-ink-secondary font-medium mb-1">Message Content</label>
              <textarea
                value={message}
                onChange={(e) => setMessage(e.target.value)}
                placeholder="Write your announcement details..."
                className="w-full bg-surface-subtle/60 border border-line rounded-lg p-2.5 text-ink-primary outline-none focus:border-brand"
                rows={4}
                required
              />
            </div>

            <div className="flex justify-end pt-2">
              <Button type="submit" isLoading={sending} className="gap-1.5">
                <Send className="w-3.5 h-3.5" /> Broadcast Notification
              </Button>
            </div>
          </form>
        </Card>

        <Card title="Broadcast Guidelines">
          <ul className="space-y-2.5 text-xs text-ink-muted leading-relaxed">
            <li>• All broadcasts are authorized and recorded in the permanent Admin Audit Log.</li>
            <li>• Announcements are delivered to the in-app notification inbox; push/SMS delivery is not configured.</li>
            <li>• Avoid sending duplicate messages in short time windows.</li>
          </ul>
        </Card>
      </div>
    </div>
  );
};
