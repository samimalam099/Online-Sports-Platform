import React, { useState } from 'react';
import { CheckCircle2, Plus, RefreshCw, MapPin } from 'lucide-react';
import { api } from '../../api/axios';
import { groundsApi } from '../../api/grounds.api';
import { adminService } from '../../services/admin.service';
import { User } from '../../types/user';
import { useToast } from '../../context/ToastContext';
import { useDebouncedValue } from '../../hooks/useDebouncedValue';
import { useStaleSafeFetch } from '../../hooks/useStaleSafeFetch';
import { PageHeader } from '../../components/common/PageHeader';
import { FilterToolbar } from '../../components/common/FilterToolbar';
import { DataTable, DataTableColumn } from '../../components/common/DataTable';
import { StatusBadge } from '../../components/common/StatusBadge';
import { Button } from '../../components/common/Button';
import { Modal } from '../../components/common/Modal';

interface DiscoveredPlace {
  placeId: string;
  name: string;
  category: string;
  address: string;
  city: string;
  state?: string;
  latitude: number;
  longitude: number;
  isPlayxeraVerified: boolean;
  source: string;
  rating?: number;
}

export const DiscoveredPlacesPage: React.FC = () => {
  const { toast } = useToast();
  const [searchTerm, setSearchTerm] = useState('');
  const debouncedSearch = useDebouncedValue(searchTerm, 300);
  const [selectedSport, setSelectedSport] = useState('Cricket');
  const [searchCenter, setSearchCenter] = useState({ latitude: 26.892, longitude: 75.805 });
  const [locationLabel, setLocationLabel] = useState('Jaipur default search center');

  const [selectedPlace, setSelectedPlace] = useState<DiscoveredPlace | null>(null);
  const [ownershipMode, setOwnershipMode] = useState<'PLATFORM' | 'PARTNER'>('PLATFORM');
  const [ownerId, setOwnerId] = useState('');
  const [groundOwners, setGroundOwners] = useState<User[]>([]);
  const [groundCity, setGroundCity] = useState('');
  const [groundState, setGroundState] = useState('');
  const [pricePerHour, setPricePerHour] = useState('');
  const [savingPlace, setSavingPlace] = useState(false);
  const [approvalError, setApprovalError] = useState<string | null>(null);

  const { data, loading, isRefreshing, error, refresh } = useStaleSafeFetch<DiscoveredPlace[]>(
    async (signal) => {
      const response = await api.get('/places/nearby', {
        signal,
        params: {
          latitude: searchCenter.latitude,
          longitude: searchCenter.longitude,
          radius: 15,
          sport: selectedSport,
        },
      });
      const json = response.data;
      const payload = json.data || json;
      return Array.isArray(payload?.data) ? payload.data : Array.isArray(payload) ? payload : [];
    },
    [selectedSport, searchCenter.latitude, searchCenter.longitude],
  );

  const openApproval = async (place: DiscoveredPlace) => {
    setSelectedPlace(place);
    setOwnershipMode('PLATFORM');
    setOwnerId('');
    setGroundCity(place.city || '');
    setGroundState(place.state || '');
    setPricePerHour('');
    setApprovalError(null);
    try {
      const result = await adminService.getUsers({
        role: 'GROUND_OWNER',
        isActive: true,
        page: 1,
        limit: 100,
      });
      setGroundOwners(result.data);
    } catch {
      setGroundOwners([]);
    }
  };

  const savePlaceAsGround = async (event: React.FormEvent) => {
    event.preventDefault();
    if (!selectedPlace) return;
    if (!groundCity.trim() || !groundState.trim()) {
      setApprovalError('Enter the venue city and state before saving this ground.');
      return;
    }
    if (pricePerHour === '' || !Number.isFinite(Number(pricePerHour)) || Number(pricePerHour) < 0) {
      setApprovalError('Enter a valid hourly price before saving this ground.');
      return;
    }
    if (ownershipMode === 'PARTNER' && !ownerId) {
      setApprovalError('Select the ground owner for this partner-owned venue.');
      return;
    }

    setSavingPlace(true);
    setApprovalError(null);
    try {
      await groundsApi.createGround({
        name: selectedPlace.name,
        city: groundCity.trim(),
        state: groundState.trim(),
        address: selectedPlace.address,
        latitude: selectedPlace.latitude,
        longitude: selectedPlace.longitude,
        sports: [selectedSport],
        groundType: 'OUTDOOR',
        pricePerHour: Number(pricePerHour),
        googlePlaceId: selectedPlace.placeId,
        ownerId: ownershipMode === 'PARTNER' ? ownerId : undefined,
      });
      toast.success(`"${selectedPlace.name}" saved as a verified ground.`);
      setSelectedPlace(null);
      await refresh();
    } catch (err: any) {
      setApprovalError(err.response?.data?.message || 'Failed to save this place as a ground.');
    } finally {
      setSavingPlace(false);
    }
  };

  const placesList = Array.isArray(data) ? data : [];
  const filteredPlaces = placesList.filter((p) => {
    const q = debouncedSearch.trim().toLowerCase();
    if (!q) return true;
    return (
      p?.name?.toLowerCase().includes(q) ||
      p?.address?.toLowerCase().includes(q) ||
      p?.category?.toLowerCase().includes(q)
    );
  });

  const columns: DataTableColumn<DiscoveredPlace>[] = [
    {
      key: 'name',
      header: 'Place & Address',
      render: (place) => (
        <div>
          <div className="font-medium text-ink-primary">{place.name}</div>
          <div className="text-[11px] text-ink-muted truncate max-w-md">{place.category} • {place.address}</div>
        </div>
      ),
    },
    {
      key: 'coords',
      header: 'Coordinates',
      render: (place) => (
        <span className="text-[11px] font-mono text-ink-muted tabular-nums">
          {place.latitude != null ? place.latitude.toFixed(4) : 'N/A'},{' '}
          {place.longitude != null ? place.longitude.toFixed(4) : 'N/A'}
        </span>
      ),
    },
    {
      key: 'status',
      header: 'Registry Status',
      render: (place) => {
        const isAcademy = place.category?.toLowerCase().includes('academy');
        const isInGroundRegistry = place.source === 'playxera_database' && !isAcademy;
        const isApproved = place.isPlayxeraVerified && !isAcademy;
        if (isAcademy) return <StatusBadge status="NEUTRAL" label="Academy Listing" />;
        if (isApproved) return <StatusBadge status="VERIFIED" label="PlayXera Verified" />;
        if (isInGroundRegistry) return <StatusBadge status="PENDING" label="Pending Verification" />;
        return <StatusBadge status="LIVE" label="Google Discovered" />;
      },
    },
    {
      key: 'actions',
      header: 'Action',
      align: 'right',
      render: (place) => {
        const isAcademy = place.category?.toLowerCase().includes('academy');
        const isInGroundRegistry = place.source === 'playxera_database' && !isAcademy;
        const isApproved = place.isPlayxeraVerified && !isAcademy;
        if (isAcademy) {
          return <span className="text-[11px] text-ink-muted">Manage in Academies</span>;
        }
        if (isApproved) {
          return (
            <span className="inline-flex items-center gap-1 text-xs text-brand font-medium">
              <CheckCircle2 className="w-3.5 h-3.5" /> Bookable
            </span>
          );
        }
        if (isInGroundRegistry) {
          return <span className="text-[11px] text-amber-600 dark:text-amber-400">Review in Grounds</span>;
        }
        return (
          <Button size="sm" onClick={() => openApproval(place)} className="gap-1">
            <Plus className="w-3.5 h-3.5" /> Add to Registry
          </Button>
        );
      },
    },
  ];

  return (
    <div className="space-y-4">
      <PageHeader
        title="Places Discovery"
        subtitle={`Searching within 15 km of ${locationLabel} (${searchCenter.latitude.toFixed(4)}, ${searchCenter.longitude.toFixed(4)}).`}
        actions={
          <>
            <Button
              variant="outline"
              size="sm"
              className="gap-1.5"
              onClick={() => {
                if (!navigator.geolocation) {
                  toast.error('Location access is not available in this browser.');
                  return;
                }
                navigator.geolocation.getCurrentPosition(
                  ({ coords }) => {
                    setSearchCenter({ latitude: coords.latitude, longitude: coords.longitude });
                    setLocationLabel('Current location');
                  },
                  () => toast.info('Location access unavailable; keeping default center.'),
                );
              }}
            >
              <MapPin className="w-3.5 h-3.5" /> Use My Location
            </Button>
            <Button variant="secondary" size="sm" onClick={refresh} disabled={isRefreshing} className="gap-1.5">
              <RefreshCw className={`w-3.5 h-3.5 ${isRefreshing ? 'animate-spin' : ''}`} />
              Refresh
            </Button>
          </>
        }
      />

      <FilterToolbar
        searchValue={searchTerm}
        onSearchChange={setSearchTerm}
        searchPlaceholder="Filter discovered venues, locality, or category..."
        hasActiveFilters={Boolean(searchTerm)}
        onClearFilters={() => setSearchTerm('')}
        filters={
          <div className="flex items-center gap-1.5 flex-wrap">
            {['Cricket', 'Football', 'Tennis', 'Badminton'].map((sport) => (
              <button
                key={sport}
                type="button"
                onClick={() => setSelectedSport(sport)}
                className={`px-2.5 py-1.5 text-xs font-medium rounded-lg transition-colors ${
                  selectedSport === sport
                    ? 'bg-brand text-white'
                    : 'bg-surface-subtle text-ink-secondary hover:bg-surface-hover'
                }`}
              >
                {sport}
              </button>
            ))}
          </div>
        }
      />

      {error && !data ? (
        <div className="p-4 bg-rose-500/10 border border-rose-500/20 rounded-xl flex items-center justify-between text-xs text-rose-600 dark:text-rose-400">
          <span>{error}</span>
          <Button variant="outline" size="sm" onClick={refresh}>Retry</Button>
        </div>
      ) : (
        <DataTable
          columns={columns}
          data={filteredPlaces}
          keyExtractor={(p) => p.placeId}
          loading={loading}
          isRefreshing={isRefreshing}
          emptyTitle="No discovered places found"
          emptyDescription="Try switching the sport filter or search query."
        />
      )}

      <Modal
        isOpen={!!selectedPlace}
        onClose={() => setSelectedPlace(null)}
        title={`Add ${selectedPlace?.name || 'discovered place'} to ground registry`}
      >
        {selectedPlace && (
          <form onSubmit={savePlaceAsGround} className="space-y-3.5 text-xs">
            <p className="text-ink-muted">
              Creates a verified, bookable ground record with real pricing and ownership.
            </p>
            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="block text-ink-secondary font-medium mb-1">City *</label>
                <input
                  type="text"
                  required
                  value={groundCity}
                  onChange={(e) => setGroundCity(e.target.value)}
                  className="w-full rounded-lg border border-line bg-surface-subtle/60 px-3 py-2 text-ink-primary outline-none focus:border-brand"
                />
              </div>
              <div>
                <label className="block text-ink-secondary font-medium mb-1">State *</label>
                <input
                  type="text"
                  required
                  value={groundState}
                  onChange={(e) => setGroundState(e.target.value)}
                  className="w-full rounded-lg border border-line bg-surface-subtle/60 px-3 py-2 text-ink-primary outline-none focus:border-brand"
                />
              </div>
            </div>
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Ownership *</label>
              <select
                value={ownershipMode}
                onChange={(e) => {
                  setOwnershipMode(e.target.value as 'PLATFORM' | 'PARTNER');
                  setOwnerId('');
                }}
                className="w-full rounded-lg border border-line bg-surface-subtle/60 px-3 py-2 text-ink-primary outline-none focus:border-brand"
              >
                <option value="PLATFORM">Platform-owned (PlayXera)</option>
                <option value="PARTNER">Partner-owned</option>
              </select>
            </div>
            {ownershipMode === 'PARTNER' && (
              <div>
                <label className="block text-ink-secondary font-medium mb-1">Ground owner *</label>
                <select
                  required
                  value={ownerId}
                  onChange={(e) => setOwnerId(e.target.value)}
                  className="w-full rounded-lg border border-line bg-surface-subtle/60 px-3 py-2 text-ink-primary outline-none focus:border-brand"
                >
                  <option value="">Select a ground owner</option>
                  {groundOwners.map((owner) => (
                    <option key={owner.id} value={owner.id}>{owner.name} — {owner.email}</option>
                  ))}
                </select>
                {groundOwners.length === 0 && (
                  <p className="mt-1 text-[11px] text-amber-600 dark:text-amber-400">No active ground-owner accounts found.</p>
                )}
              </div>
            )}
            <div>
              <label className="block text-ink-secondary font-medium mb-1">Price per hour (₹) *</label>
              <input
                type="number"
                min="0"
                required
                value={pricePerHour}
                onChange={(e) => setPricePerHour(e.target.value)}
                className="w-full rounded-lg border border-line bg-surface-subtle/60 px-3 py-2 text-ink-primary outline-none focus:border-brand"
              />
            </div>
            {approvalError && (
              <p role="alert" className="text-xs text-rose-600 dark:text-rose-400">{approvalError}</p>
            )}
            <div className="flex justify-end gap-2 pt-3 border-t border-line">
              <Button variant="outline" type="button" onClick={() => setSelectedPlace(null)}>
                Cancel
              </Button>
              <Button type="submit" isLoading={savingPlace}>
                Save as Verified Ground
              </Button>
            </div>
          </form>
        )}
      </Modal>
    </div>
  );
};
