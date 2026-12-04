import React, { useState } from 'react';
import { adminService } from '../../services/admin.service';
import { Card } from '../../components/common/Card';
import { Button } from '../../components/common/Button';
import { Role } from '../../types/user';
import { Bell, Send, CheckCircle2 } from 'lucide-react';

export const NotificationsPage: React.FC = () => {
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
      setSuccessMsg('Notification broadcast recorded successfully & logged in Audit Trail.');
      setTitle('');
      setMessage('');
      setTargetRole('');
    } catch (err: any) {
      console.error('Failed to broadcast announcement:', err);
      setErrorMsg(err.response?.data?.message || 'Failed to create the in-app announcement.');
    } finally {
      setSending(false);
    }
  };

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-xl font-bold text-slate-100">Broadcast Notifications</h2>
        <p className="text-xs text-slate-400 mt-1">Create in-app inbox announcements for users. This does not send push notifications or SMS.</p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <Card title="Compose Announcement" className="lg:col-span-2">
          {successMsg && (
            <div className="mb-4 p-3 bg-emerald-500/10 border border-emerald-500/20 rounded-xl flex items-center gap-2 text-xs text-emerald-400">
              <CheckCircle2 className="w-4 h-4 shrink-0" />
              <span>{successMsg}</span>
            </div>
          )}
          {errorMsg && (
            <div role="alert" className="mb-4 rounded-xl border border-rose-500/20 bg-rose-500/10 p-3 text-xs text-rose-400">
              {errorMsg}
            </div>
          )}

          <form onSubmit={handleBroadcast} className="space-y-4 text-xs">
            <div>
              <label className="block text-slate-300 font-medium mb-1">Target Audience</label>
              <select
                value={targetRole}
                onChange={(e) => setTargetRole(e.target.value as Role | '')}
                className="w-full bg-slate-950 border border-slate-800 rounded-lg p-2.5 text-slate-200"
              >
                <option value="">All Users (Broadcast)</option>
                <option value="PLAYER">Players Only</option>
                <option value="ORGANIZER">Organizers Only</option>
                <option value="COACH">Coaches Only</option>
                <option value="GROUND_OWNER">Ground Owners Only</option>
              </select>
            </div>

            <div>
              <label className="block text-slate-300 font-medium mb-1">Notification Title</label>
              <input
                type="text"
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                placeholder="e.g. Tournament Registration Opening"
                className="w-full bg-slate-950 border border-slate-800 rounded-lg p-2.5 text-slate-200"
                required
              />
            </div>

            <div>
              <label className="block text-slate-300 font-medium mb-1">Message Content</label>
              <textarea
                value={message}
                onChange={(e) => setMessage(e.target.value)}
                placeholder="Write your announcement details..."
                className="w-full bg-slate-950 border border-slate-800 rounded-lg p-2.5 text-slate-200"
                rows={4}
                required
              />
            </div>

            <div className="flex justify-end pt-3">
              <Button type="submit" isLoading={sending}>
                <Send className="w-4 h-4 mr-1.5" /> Broadcast Notification
              </Button>
            </div>
          </form>
        </Card>

        <Card title="Broadcast Security Guidelines">
          <div className="space-y-3 text-xs text-slate-400">
            <p>• All broadcasts are authorized and recorded in the permanent Admin Audit Log.</p>
            <p>• Announcements are saved to the in-app notification inbox; push/SMS delivery is not configured.</p>
            <p>• Avoid sending duplicate messages in short time windows.</p>
          </div>
        </Card>
      </div>
    </div>
  );
};
