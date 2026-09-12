import React, { useEffect, useState } from 'react';
import { adminService } from '../../services/admin.service';
import { AuditLog } from '../../types/audit';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { TableSkeleton } from '../../components/common/Skeleton';
import { EmptyState } from '../../components/common/EmptyState';
import { FileText, Search, ShieldCheck } from 'lucide-react';

export const AuditLogsPage: React.FC = () => {
  const [logs, setLogs] = useState<AuditLog[]>([]);
  const [meta, setMeta] = useState({ page: 1, limit: 10, total: 0, totalPages: 1 });
  const [search, setSearch] = useState('');
  const [loading, setLoading] = useState(true);

  const fetchLogs = async () => {
    setLoading(true);
    try {
      const res = await adminService.getAuditLogs({
        search,
        page: meta.page,
        limit: meta.limit,
      });
      setLogs(Array.isArray(res.data) ? res.data : []);
      setMeta(res.meta || { page: 1, limit: 20, total: 0, totalPages: 1 });
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchLogs();
  }, [meta.page]);

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-xl font-bold text-slate-100">Admin Audit Trail</h2>
        <p className="text-xs text-slate-400 mt-1">Immutable record of administrator actions and system modifications.</p>
      </div>

      <Card title={`Audit Records (${meta.total})`}>
        {loading ? (
          <TableSkeleton />
        ) : logs.length === 0 ? (
          <EmptyState title="No audit logs recorded" description="Admin actions like status updates or broadcasts will appear here." />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs text-slate-300">
              <thead className="bg-slate-950/60 text-slate-400 uppercase tracking-wider text-[10px]">
                <tr>
                  <th className="py-3 px-4">Admin</th>
                  <th className="py-3 px-4">Action</th>
                  <th className="py-3 px-4">Resource</th>
                  <th className="py-3 px-4">Metadata</th>
                  <th className="py-3 px-4">Timestamp</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60">
                {logs.map((l) => (
                  <tr key={l.id} className="hover:bg-slate-800/40">
                    <td className="py-3 px-4 font-semibold text-slate-100">{l.admin?.name || 'Admin'}</td>
                    <td className="py-3 px-4">
                      <Badge variant="info">{l.action}</Badge>
                    </td>
                    <td className="py-3 px-4 text-slate-400">{l.resourceType}</td>
                    <td className="py-3 px-4 text-slate-400 font-mono text-[11px] max-w-xs truncate">
                      {JSON.stringify(l.metadata)}
                    </td>
                    <td className="py-3 px-4 text-slate-400">
                      {new Date(l.createdAt).toLocaleString()}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>
    </div>
  );
};
