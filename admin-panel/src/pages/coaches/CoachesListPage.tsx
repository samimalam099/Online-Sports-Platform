import React, { useEffect, useState } from 'react';
import { coachesService } from '../../services/coaches.service';
import { Coach } from '../../types/coach';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { TableSkeleton } from '../../components/common/Skeleton';
import { EmptyState } from '../../components/common/EmptyState';
import { CheckCircle, XCircle, UserCheck } from 'lucide-react';

export const CoachesListPage: React.FC = () => {
  const [coaches, setCoaches] = useState<Coach[]>([]);
  const [meta, setMeta] = useState({ page: 1, limit: 10, total: 0, totalPages: 1 });
  const [verifiedFilter, setVerifiedFilter] = useState('');
  const [loading, setLoading] = useState(true);

  const fetchCoaches = async () => {
    setLoading(true);
    try {
      const res = await coachesService.getCoaches({
        verified: verifiedFilter || undefined,
        page: meta.page,
        limit: meta.limit,
      });
      setCoaches(Array.isArray(res.data) ? res.data : []);
      setMeta(res.meta || { page: 1, limit: 20, total: 0, totalPages: 1 });
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchCoaches();
  }, [meta.page, verifiedFilter]);

  const handleVerify = async (id: string, status: 'APPROVED' | 'REJECTED') => {
    try {
      await coachesService.updateVerification(id, status);
      fetchCoaches();
    } catch (err) {
      console.error(err);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Coach Moderation & Verification</h2>
          <p className="text-xs text-slate-400 mt-1">Audit certifications and verify coach profiles.</p>
        </div>
        <select
          value={verifiedFilter}
          onChange={(e) => setVerifiedFilter(e.target.value)}
          className="bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
        >
          <option value="">All Verification Statuses</option>
          <option value="false">Pending Verification</option>
          <option value="true">Verified Coaches</option>
        </select>
      </div>

      <Card title={`Registered Coaches (${meta.total})`}>
        {loading ? (
          <TableSkeleton />
        ) : coaches.length === 0 ? (
          <EmptyState title="No coaches found" description="Try selecting a different verification filter." />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs text-slate-300">
              <thead className="bg-slate-950/60 text-slate-400 uppercase tracking-wider text-[10px]">
                <tr>
                  <th className="py-3 px-4">Coach Name</th>
                  <th className="py-3 px-4">Specialization</th>
                  <th className="py-3 px-4">Experience</th>
                  <th className="py-3 px-4">Verification</th>
                  <th className="py-3 px-4 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60">
                {coaches.map((c) => (
                  <tr key={c.id} className="hover:bg-slate-800/40">
                    <td className="py-3 px-4 font-semibold text-slate-100">{c.user?.name || 'Unknown Coach'}</td>
                    <td className="py-3 px-4 text-slate-400">{c.specialization}</td>
                    <td className="py-3 px-4 text-slate-400">{c.experienceYears} Years</td>
                    <td className="py-3 px-4">
                      <Badge variant={c.verificationStatus === 'VERIFIED' ? 'success' : c.verificationStatus === 'REJECTED' ? 'danger' : 'warning'}>
                        {c.verificationStatus}
                      </Badge>
                    </td>
                    <td className="py-3 px-4 text-right space-x-2">
                      {c.verificationStatus === 'PENDING' && (
                        <>
                          <Button variant="primary" size="sm" onClick={() => handleVerify(c.id, 'APPROVED')}>
                            <CheckCircle className="w-3.5 h-3.5 mr-1" /> Approve
                          </Button>
                          <Button variant="danger" size="sm" onClick={() => handleVerify(c.id, 'REJECTED')}>
                            <XCircle className="w-3.5 h-3.5 mr-1" /> Reject
                          </Button>
                        </>
                      )}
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
