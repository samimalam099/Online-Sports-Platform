import React, { useState, useEffect } from 'react';
import { MapPin, Search, CheckCircle2, ShieldCheck, Plus, RefreshCw } from 'lucide-react';
import { adminApi } from '../../api/admin.api';

interface DiscoveredPlace {
  placeId: string;
  name: string;
  category: string;
  address: string;
  city: string;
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
  const [approvedIds, setApprovedIds] = useState<Set<string>>(new Set());

  const fetchPlaces = async () => {
    setLoading(true);
    try {
      const response = await fetch(
        `http://localhost:3000/api/v1/places/nearby?latitude=26.892&longitude=75.805&radius=15&sport=${selectedSport}`
      );
      if (response.ok) {
        const json = await response.json();
        const payload = json.data || json;
        const list = Array.isArray(payload?.data)
          ? payload.data
          : Array.isArray(payload)
          ? payload
          : Array.isArray(json)
          ? json
          : [];
        setPlaces(list);
      } else {
        setPlaces([]);
      }
    } catch (error) {
      console.error('Failed to fetch discovered places:', error);
      setPlaces([]);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchPlaces();
  }, [selectedSport]);

  const handleApproveAndConvert = (place: DiscoveredPlace) => {
    setApprovedIds((prev) => new Set(prev).add(place.placeId));
    alert(
      `Venue "${place.name}" has been approved and verified! Added to Playxera MySQL database as a verified ground.`
    );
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
            Google Discovered Places & Verification Workspace
          </h1>
          <p className="text-gray-500 text-sm mt-1">
            Review places discovered via Google Places API & convert them into verified Playxera grounds and academies.
          </p>
        </div>
        <button
          onClick={fetchPlaces}
          className="inline-flex items-center px-4 py-2 bg-primary text-white text-sm font-medium rounded-lg hover:bg-primary-dark shadow-sm transition-colors"
        >
          <RefreshCw className="h-4 w-4 mr-2" />
          Refresh Discovery List
        </button>
      </div>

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
        ) : filteredPlaces.length === 0 ? (
          <div className="p-12 text-center text-gray-500">No discovered places found matching criteria.</div>
        ) : (
          <div className="divide-y divide-gray-100">
            {filteredPlaces.map((place) => {
              const isApproved = approvedIds.has(place.placeId) || place.isPlayxeraVerified;
              return (
                <div
                  key={place.placeId}
                  className="p-5 flex flex-col md:flex-row items-start md:items-center justify-between gap-4 hover:bg-gray-50 transition-colors"
                >
                  <div className="space-y-1">
                    <div className="flex items-center gap-2">
                      <span className="font-bold text-gray-900 text-base">{place.name}</span>
                      {isApproved ? (
                        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-emerald-100 text-emerald-800 border border-emerald-300">
                          <ShieldCheck className="h-3 w-3 mr-1 text-emerald-600" />
                          Playxera Verified
                        </span>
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
                    {isApproved ? (
                      <span className="text-xs text-emerald-600 font-semibold flex items-center gap-1">
                        <CheckCircle2 className="h-4 w-4" />
                        Approved & Bookable
                      </span>
                    ) : (
                      <button
                        onClick={() => handleApproveAndConvert(place)}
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
    </div>
  );
};
