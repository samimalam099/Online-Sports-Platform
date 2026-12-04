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
  const [appliedSearch, setAppliedSearch] = useState('');
  const [loading, setLoading] = useState(true);
  const [loadError, setLoadError] = useState<string | null>(null);

  const fetchLogs = async () => {
    setLoading(true);
    setLoadError(null);
    try {
      const res = await adminService.getAuditLogs({
        search: appliedSearch || undefined,
        page: meta.page,
        limit: meta.limit,
      });
      setLogs(Array.isArray(res.data) ? res.data : []);
      setMeta(res.meta || { page: 1, limit: 20, total: 0, totalPages: 1 });
    } catch (err) {
      console.error(err);
      setLoadError('Failed to load audit records. Please retry.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchLogs();
  }, [meta.page, appliedSearch]);

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-xl font-bold text-slate-100">Admin Audit Trail</h2>
        <p className="text-xs text-slate-400 mt-1">Immutable record of administrator actions and system modifications.</p>
      </div>

      <Card title={`Audit Records (${meta.total})`}>
        <form
          onSubmit={(event) => {
            event.preventDefault();
            setMeta((prev) => ({ ...prev, page: 1 }));
            setAppliedSearch(search.trim());
          }}
          className="mb-4 flex gap-2"
        >
          <div className="relative flex-1">
            <Search className="absolute left-3 top-2.5 h-4 w-4 text-slate-500" />
            <input
              value={search}
              onChange={(event) => setSearch(event.target.value)}
              placeholder="Search action, resource, or administrator..."
              className="w-full rounded-lg border border-slate-800 bg-slate-950 py-2 pl-9 pr-3 text-xs text-slate-200"
            />
          </div>
          <button type="submit" className="rounded-lg border border-slate-700 px-3 py-2 text-xs text-slate-200">
            Search
          </button>
        </form>
        {loading ? (
          <TableSkeleton />
        ) : loadError ? (
          <div className="p-8 text-center text-xs text-rose-400">{loadError}</div>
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
        {!loading && !loadError && (
          <div className="mt-4 flex items-center justify-between text-xs text-slate-400">
            <span>Page {meta.page} of {meta.totalPages}</span>
            <div className="flex gap-2">
              <button
                type="button"
                disabled={meta.page <= 1}
                onClick={() => setMeta((prev) => ({ ...prev, page: prev.page - 1 }))}
                className="rounded border border-slate-700 px-3 py-1.5 disabled:opacity-40"
              >
                Previous
              </button>
              <button
                type="button"
                disabled={meta.page >= meta.totalPages}
                onClick={() => setMeta((prev) => ({ ...prev, page: prev.page + 1 }))}
                className="rounded border border-slate-700 px-3 py-1.5 disabled:opacity-40"
              >
                Next
              </button>
            </div>
          </div>
        )}
      </Card>
    </div>
  );
};
