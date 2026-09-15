import React, { useEffect, useState } from 'react';
import { academiesService } from '../../services/academies.service';
import { Academy } from '../../types/academy';
import { Card } from '../../components/common/Card';
import { Badge } from '../../components/common/Badge';
import { Button } from '../../components/common/Button';
import { TableSkeleton } from '../../components/common/Skeleton';
import { EmptyState } from '../../components/common/EmptyState';
import { LocationMap, LocationMapItem } from '../../components/common/LocationMap';
import { CheckCircle, XCircle, Building2, MapPin, Eye, Map } from 'lucide-react';
import { Link } from 'react-router-dom';

export const AcademiesListPage: React.FC = () => {
  const [academies, setAcademies] = useState<Academy[]>([]);
  const [meta, setMeta] = useState({ page: 1, limit: 10, total: 0, totalPages: 1 });
  const [verifiedFilter, setVerifiedFilter] = useState('');
  const [loading, setLoading] = useState(true);
  const [showMap, setShowMap] = useState(false);

  const fetchAcademies = async () => {
    setLoading(true);
    try {
      const res = await academiesService.getAcademies({
        verified: verifiedFilter || undefined,
        page: meta.page,
        limit: meta.limit,
      });
      setAcademies(Array.isArray(res.data) ? res.data : []);
      setMeta(res.meta || { page: 1, limit: 20, total: 0, totalPages: 1 });
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchAcademies();
  }, [meta.page, verifiedFilter]);

  const handleVerify = async (id: string, status: 'APPROVED' | 'REJECTED') => {
    try {
      await academiesService.updateVerification(id, status);
      fetchAcademies();
    } catch (err) {
      console.error(err);
    }
  };

  const mapItems: LocationMapItem[] = academies
    .filter((a) => a.latitude !== undefined && a.longitude !== undefined && a.latitude !== null && a.longitude !== null)
    .map((a) => ({
      id: a.id,
      name: a.academyName,
      latitude: a.latitude!,
      longitude: a.longitude!,
      subtitle: `${a.city || 'Location'}, ${a.state || ''}`,
      category: a.verificationStatus,
    }));

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-bold text-slate-100">Academy Moderation & Verification</h2>
          <p className="text-xs text-slate-400 mt-1">Review, approve, or reject sports academy verification requests.</p>
        </div>
        <div className="flex items-center gap-3">
          <Button
            variant={showMap ? 'primary' : 'outline'}
            size="sm"
            onClick={() => setShowMap(!showMap)}
          >
            <Map className="w-4 h-4 mr-1.5" />
            {showMap ? 'Hide Map' : 'OpenStreetMap View'}
          </Button>
          <select
            value={verifiedFilter}
            onChange={(e) => setVerifiedFilter(e.target.value)}
            className="bg-slate-950 border border-slate-800 rounded-lg px-3 py-2 text-xs text-slate-200"
          >
            <option value="">All Verification Statuses</option>
            <option value="false">Pending Verification</option>
            <option value="true">Verified Academies</option>
          </select>
        </div>
      </div>

      {showMap && (
        <Card title="OpenStreetMap Academy Locations">
          <LocationMap items={mapItems} height="350px" />
        </Card>
      )}

      <Card title={`Registered Academies (${meta.total})`}>
        {loading ? (
          <TableSkeleton />
        ) : academies.length === 0 ? (
          <EmptyState title="No academies found" description="Try selecting a different verification filter." />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs text-slate-300">
              <thead className="bg-slate-950/60 text-slate-400 uppercase tracking-wider text-[10px]">
                <tr>
                  <th className="py-3 px-4">Academy Name</th>
                  <th className="py-3 px-4">Location</th>
                  <th className="py-3 px-4">Owner</th>
                  <th className="py-3 px-4">Verification</th>
                  <th className="py-3 px-4 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60">
                {academies.map((a) => (
                  <tr key={a.id} className="hover:bg-slate-800/40">
                    <td className="py-3 px-4 font-semibold text-slate-100">{a.academyName}</td>
                    <td className="py-3 px-4 text-slate-400">
                      <div className="flex items-center gap-1">
                        <MapPin className="w-3.5 h-3.5 text-slate-500 shrink-0" />
                        <span>{a.city || 'N/A'}, {a.state || 'N/A'}</span>
                      </div>
                    </td>
                    <td className="py-3 px-4 text-slate-400">{a.owner?.name || 'Unknown Owner'}</td>
                    <td className="py-3 px-4">
                      <Badge variant={a.verificationStatus === 'VERIFIED' ? 'success' : a.verificationStatus === 'REJECTED' ? 'danger' : 'warning'}>
                        {a.verificationStatus}
                      </Badge>
                    </td>
                    <td className="py-3 px-4 text-right space-x-2">
                      {a.verificationStatus === 'PENDING' && (
                        <>
                          <Button variant="primary" size="sm" onClick={() => handleVerify(a.id, 'APPROVED')}>
                            <CheckCircle className="w-3.5 h-3.5 mr-1" /> Approve
                          </Button>
                          <Button variant="danger" size="sm" onClick={() => handleVerify(a.id, 'REJECTED')}>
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
