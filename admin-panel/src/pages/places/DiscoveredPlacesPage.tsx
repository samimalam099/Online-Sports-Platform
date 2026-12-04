import React, { useState, useEffect } from 'react';
import { MapPin, Search, CheckCircle2, ShieldCheck, Plus, RefreshCw } from 'lucide-react';
import { api } from '../../api/axios';
import { groundsApi } from '../../api/grounds.api';
import { adminService } from '../../services/admin.service';
import { User } from '../../types/user';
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
  const [places, setPlaces] = useState<DiscoveredPlace[]>([]);
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedSport, setSelectedSport] = useState('Cricket');
  const [searchCenter, setSearchCenter] = useState({ latitude: 26.892, longitude: 75.805 });
  const [locationLabel, setLocationLabel] = useState('Jaipur default search center');
  const [loadError, setLoadError] = useState<string | null>(null);
  const [selectedPlace, setSelectedPlace] = useState<DiscoveredPlace | null>(null);
  const [ownershipMode, setOwnershipMode] = useState<'PLATFORM' | 'PARTNER'>('PLATFORM');
  const [ownerId, setOwnerId] = useState('');
  const [groundOwners, setGroundOwners] = useState<User[]>([]);
  const [groundCity, setGroundCity] = useState('');
  const [groundState, setGroundState] = useState('');
  const [pricePerHour, setPricePerHour] = useState('');
  const [savingPlace, setSavingPlace] = useState(false);
  const [approvalError, setApprovalError] = useState<string | null>(null);

  const fetchPlaces = async () => {
    setLoading(true);
    setLoadError(null);
    try {
      const response = await api.get('/places/nearby', {
        params: {
          latitude: searchCenter.latitude,
          longitude: searchCenter.longitude,
          radius: 15,
          sport: selectedSport,
        },
      });
      const json = response.data;
      const payload = json.data || json;
      const list = Array.isArray(payload?.data) ? payload.data : Array.isArray(payload) ? payload : [];
      setPlaces(list);
    } catch (error: any) {
      console.error('Failed to fetch discovered places:', error);
      setPlaces([]);
      setLoadError(error.response?.data?.message || 'Failed to load discovered places.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchPlaces();
  }, [selectedSport, searchCenter]);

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
    } catch (error) {
      console.error('Failed to load ground owners:', error);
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
      setSelectedPlace(null);
      await fetchPlaces();
    } catch (error: any) {
      console.error('Failed to add discovered place:', error);
      setApprovalError(error.response?.data?.message || 'Failed to save this place as a ground.');
    } finally {
      setSavingPlace(false);
    }
  };

  const placesList = Array.isArray(places) ? places : [];
  const filteredPlaces = placesList.filter(
    (p) =>
      p?.name?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      p?.address?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      p?.category?.toLowerCase().includes(searchTerm.toLowerCase())
  );

  return (
    <div className="space-y-6">
      {/* Page Header */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-gray-900 flex items-center gap-2">
            <MapPin className="h-7 w-7 text-primary" />
            Nearby Sports Venue Discovery
          </h1>
          <p className="text-gray-500 text-sm mt-1">
            Google listings are not bookable until an administrator adds them to the ground registry with real pricing and ownership.
          </p>
        </div>
        <button
          onClick={fetchPlaces}
          className="inline-flex items-center px-4 py-2 bg-primary text-white text-sm font-medium rounded-lg hover:bg-primary-dark shadow-sm transition-colors"
        >
          <RefreshCw className="h-4 w-4 mr-2" />
          Refresh Discovery List
        </button>
        <button
          type="button"
          onClick={() => {
            if (!navigator.geolocation) {
              setLoadError('Location access is not available in this browser.');
              return;
            }
            navigator.geolocation.getCurrentPosition(
              ({ coords }) => {
                setSearchCenter({ latitude: coords.latitude, longitude: coords.longitude });
                setLocationLabel('Current location');
              },
                        () => setLocationLabel(`${locationLabel} (location access unavailable)`),
            );
          }}
          className="inline-flex items-center px-4 py-2 border border-gray-300 text-gray-700 text-sm font-medium rounded-lg hover:bg-gray-50"
        >
          Use My Location
        </button>
      </div>
      <p className="text-xs text-gray-500">
        Searching within 15 km of {locationLabel} ({searchCenter.latitude.toFixed(4)}, {searchCenter.longitude.toFixed(4)}).
      </p>

      {/* Filters Bar */}
      <div className="bg-white p-4 rounded-xl border border-gray-200 shadow-sm flex flex-col md:flex-row gap-4 justify-between">
        <div className="relative flex-1">
          <Search className="absolute left-3 top-2.5 h-4 w-4 text-gray-400" />
          <input
            type="text"
            placeholder="Search discovered grounds, locality, or category..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="w-full pl-9 pr-4 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-primary focus:border-transparent outline-none"
          />
        </div>

        <div className="flex gap-2">
          {['Cricket', 'Football', 'Tennis', 'Badminton'].map((sport) => (
            <button
              key={sport}
              onClick={() => setSelectedSport(sport)}
              className={`px-3 py-1.5 text-xs font-semibold rounded-lg transition-colors ${
                selectedSport === sport
                  ? 'bg-primary text-white'
                  : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
              }`}
            >
              {sport}
            </button>
          ))}
        </div>
      </div>

      {/* Places List */}
      <div className="bg-white rounded-xl border border-gray-200 shadow-sm overflow-hidden">
        {loading ? (
          <div className="p-12 text-center text-gray-500">Loading discovered sports places...</div>
        ) : loadError ? (
          <div className="p-12 text-center text-red-600">{loadError}</div>
        ) : filteredPlaces.length === 0 ? (
          <div className="p-12 text-center text-gray-500">No discovered places found matching criteria.</div>
        ) : (
          <div className="divide-y divide-gray-100">
            {filteredPlaces.map((place) => {
              const isAcademy = place.category?.toLowerCase().includes('academy');
              const isInGroundRegistry = place.source === 'playxera_database' && !isAcademy;
              const isApproved = place.isPlayxeraVerified && !isAcademy;
              return (
                <div
                  key={place.placeId}
                  className="p-5 flex flex-col md:flex-row items-start md:items-center justify-between gap-4 hover:bg-gray-50 transition-colors"
                >
                  <div className="space-y-1">
                    <div className="flex items-center gap-2">
                      <span className="font-bold text-gray-900 text-base">{place.name}</span>
                      {isAcademy ? (
                        <span className="text-xs font-semibold text-slate-500">Academy listing</span>
                      ) : isApproved ? (
                        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-emerald-100 text-emerald-800 border border-emerald-300">
                          <ShieldCheck className="h-3 w-3 mr-1 text-emerald-600" />
                          Playxera Verified
                        </span>
                      ) : isInGroundRegistry ? (
                        <span className="text-xs font-semibold text-amber-700">In ground registry · pending verification</span>
                      ) : (
                        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-blue-100 text-blue-800 border border-blue-300">
                          Google Maps Discovered
                        </span>
                      )}
                    </div>
                    <p className="text-xs text-gray-500">
                      {place.category} • {place.address}
                    </p>
                    <p className="text-xs text-gray-400">
                      Place ID: {place.placeId} | Coords: ({place.latitude != null ? place.latitude.toFixed(4) : 'N/A'}, {place.longitude != null ? place.longitude.toFixed(4) : 'N/A'})
                    </p>
                  </div>

                  <div className="flex items-center gap-3 w-full md:w-auto justify-end">
                    {isAcademy ? (
                      <span className="text-xs text-gray-500">Academy discovery only; create academy records in Academy Moderation</span>
                    ) : isApproved ? (
                      <span className="text-xs text-emerald-600 font-semibold flex items-center gap-1">
                        <CheckCircle2 className="h-4 w-4" />
                        Approved & Bookable
                      </span>
                    ) : isInGroundRegistry ? (
                      <span className="text-xs text-amber-600">Ground already exists; review it in Grounds Management</span>
                    ) : (
                      <button
                        onClick={() => openApproval(place)}
                        className="inline-flex items-center px-3.5 py-1.5 bg-emerald-600 text-white text-xs font-semibold rounded-lg hover:bg-emerald-700 shadow-sm transition-colors"
                      >
                        <Plus className="h-3.5 w-3.5 mr-1" />
                        Approve & Save in Playxera DB
                      </button>
                    )}
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </div>
      <Modal
        isOpen={!!selectedPlace}
        onClose={() => setSelectedPlace(null)}
        title={`Add ${selectedPlace?.name || 'discovered place'} to ground registry`}
      >
        {selectedPlace && (
          <form onSubmit={savePlaceAsGround} className="space-y-4">
            <p className="text-xs text-gray-500">
              This creates a verified, bookable ground record. Choose who operates it and enter its real hourly price.
            </p>
            <div>
              <label className="mb-1 block text-xs text-gray-600">City *</label>
              <input
                type="text"
                required
                value={groundCity}
                onChange={(event) => setGroundCity(event.target.value)}
                className="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="mb-1 block text-xs text-gray-600">State *</label>
              <input
                type="text"
                required
                value={groundState}
                onChange={(event) => setGroundState(event.target.value)}
                className="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm"
              />
            </div>
            <div>
              <label className="mb-1 block text-xs text-gray-600">Ownership *</label>
              <select
                value={ownershipMode}
                onChange={(event) => {
                  setOwnershipMode(event.target.value as 'PLATFORM' | 'PARTNER');
                  setOwnerId('');
                }}
                className="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm"
              >
                <option value="PLATFORM">Platform-owned (Playxera)</option>
                <option value="PARTNER">Partner-owned</option>
              </select>
            </div>
            {ownershipMode === 'PARTNER' && (
              <div>
                <label className="mb-1 block text-xs text-gray-600">Ground owner *</label>
                <select
                  required
                  value={ownerId}
                  onChange={(event) => setOwnerId(event.target.value)}
                  className="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm"
                >
                  <option value="">Select a ground owner</option>
                  {groundOwners.map((owner) => (
                    <option key={owner.id} value={owner.id}>{owner.name} — {owner.email}</option>
                  ))}
                </select>
                {groundOwners.length === 0 && <p className="mt-1 text-xs text-amber-700">No active ground-owner accounts found.</p>}
              </div>
            )}
            <div>
              <label className="mb-1 block text-xs text-gray-600">Price per hour (₹) *</label>
              <input
                type="number"
                min="0"
                required
                value={pricePerHour}
                onChange={(event) => setPricePerHour(event.target.value)}
                className="w-full rounded-lg border border-gray-300 px-3 py-2 text-sm"
              />
            </div>
            {approvalError && <p role="alert" className="text-xs text-red-600">{approvalError}</p>}
            <div className="flex justify-end gap-2">
              <button type="button" onClick={() => setSelectedPlace(null)} className="rounded-lg border border-gray-300 px-3 py-2 text-sm">
                Cancel
              </button>
              <button type="submit" disabled={savingPlace} className="rounded-lg bg-emerald-600 px-3 py-2 text-sm font-semibold text-white disabled:opacity-50">
                {savingPlace ? 'Saving...' : 'Save as verified ground'}
              </button>
            </div>
          </form>
        )}
      </Modal>
    </div>
  );
};
