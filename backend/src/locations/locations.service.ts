import { Injectable, Logger, BadRequestException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PrismaService } from '../prisma/prisma.service';

export interface LocationSearchResult {
  id: string;
  name: string;
  address: string;
  city?: string;
  state?: string;
  latitude: number;
  longitude: number;
  type: string;
  distanceKm?: number;
  distanceText?: string;
}

const POPULAR_VENUES: LocationSearchResult[] = [
  {
    id: 'venue_sms_jaipur',
    name: 'Sawai Mansingh (SMS) Stadium',
    address: 'Ambedkar Circle, Jan Path, Lal Kothi, Jaipur, Rajasthan 302005',
    city: 'Jaipur',
    state: 'Rajasthan',
    latitude: 26.8924,
    longitude: 75.8052,
    type: 'STADIUM',
  },
  {
    id: 'venue_skit_jaipur',
    name: 'SKIT Cricket Ground (Swami Keshwanand)',
    address: 'Ram Nagariya Road, SKIT Campus, Jagatpura, Jaipur, Rajasthan 302017',
    city: 'Jaipur',
    state: 'Rajasthan',
    latitude: 26.8229,
    longitude: 75.8660,
    type: 'GROUND',
  },
  {
    id: 'venue_ru_jaipur',
    name: 'Rajasthan University Sports Complex',
    address: 'JLN Marg, Near Gandhi Circle, Jaipur, Rajasthan 302004',
    city: 'Jaipur',
    state: 'Rajasthan',
    latitude: 26.8898,
    longitude: 75.8153,
    type: 'SPORTS_COMPLEX',
  },
  {
    id: 'venue_wankhede_mumbai',
    name: 'Wankhede Stadium',
    address: 'Vinoo Mankad Rd, Churchgate, Mumbai, Maharashtra 400020',
    city: 'Mumbai',
    state: 'Maharashtra',
    latitude: 18.9389,
    longitude: 72.8258,
    type: 'STADIUM',
  },
  {
    id: 'venue_modi_ahmedabad',
    name: 'Narendra Modi Stadium',
    address: 'Stadium Rd, Motera, Ahmedabad, Gujarat 380005',
    city: 'Ahmedabad',
    state: 'Gujarat',
    latitude: 23.0917,
    longitude: 72.5975,
    type: 'STADIUM',
  },
  {
    id: 'venue_eden_kolkata',
    name: 'Eden Gardens Stadium',
    address: 'B.B.D. Bagh, Kolkata, West Bengal 700021',
    city: 'Kolkata',
    state: 'West Bengal',
    latitude: 22.5646,
    longitude: 88.3433,
    type: 'STADIUM',
  },
  {
    id: 'venue_arun_delhi',
    name: 'Arun Jaitley Stadium',
    address: 'Bahadur Shah Zafar Marg, Feroze Shah Kotla, New Delhi 110002',
    city: 'New Delhi',
    state: 'Delhi',
    latitude: 28.6377,
    longitude: 77.2423,
    type: 'STADIUM',
  },
  {
    id: 'venue_chinnaswamy_blr',
    name: 'M. Chinnaswamy Stadium',
    address: 'Cubbon Road, Shivaji Nagar, Bengaluru, Karnataka 560001',
    city: 'Bengaluru',
    state: 'Karnataka',
    latitude: 12.9788,
    longitude: 77.5996,
    type: 'STADIUM',
  },
  {
    id: 'venue_chepauk_chennai',
    name: 'MA Chidambaram Stadium (Chepauk)',
    address: 'Wallajah Rd, Chepauk, Triplicane, Chennai, Tamil Nadu 600005',
    city: 'Chennai',
    state: 'Tamil Nadu',
    latitude: 13.0628,
    longitude: 80.2794,
    type: 'STADIUM',
  },
  {
    id: 'venue_rajiv_hyd',
    name: 'Rajiv Gandhi International Cricket Stadium',
    address: 'Ramanthapur Rd, Uppal, Hyderabad, Telangana 500039',
    city: 'Hyderabad',
    state: 'Telangana',
    latitude: 17.4065,
    longitude: 78.5591,
    type: 'STADIUM',
  },
];

@Injectable()
export class LocationsService {
  private readonly logger = new Logger(LocationsService.name);
  private readonly searchCache = new Map<string, { data: LocationSearchResult[]; timestamp: number }>();

  constructor(
    private readonly prisma: PrismaService,
    private readonly configService: ConfigService,
  ) {}

  async searchLocation(query: string, userLat?: number, userLng?: number): Promise<LocationSearchResult[]> {
    const q = (query || '').trim();

    // If query is empty, return popular venues
    if (!q) {
      return this.enrichWithDistance(POPULAR_VENUES, userLat, userLng);
    }

    const cacheKey = `${q.toLowerCase()}_${userLat ? userLat.toFixed(2) : ''}_${userLng ? userLng.toFixed(2) : ''}`;
    const cached = this.searchCache.get(cacheKey);
    if (cached && Date.now() - cached.timestamp < 10 * 60 * 1000) {
      return cached.data;
    }

    const results: LocationSearchResult[] = [];

    // 1. Check popular venues matching query
    const lowerQ = q.toLowerCase();
    for (const pv of POPULAR_VENUES) {
      if (
        pv.name.toLowerCase().includes(lowerQ) ||
        pv.address.toLowerCase().includes(lowerQ) ||
        (pv.city && pv.city.toLowerCase().includes(lowerQ))
      ) {
        results.push({ ...pv });
      }
    }

    // 2. Search local registered grounds & academies in Prisma DB
    try {
      const [grounds, academies] = await Promise.all([
        this.prisma.ground.findMany({
          where: {
            OR: [
              { name: { contains: q } },
              { city: { contains: q } },
              { state: { contains: q } },
              { address: { contains: q } },
            ],
          },
          take: 5,
        }),
        this.prisma.academy.findMany({
          where: {
            OR: [
              { academyName: { contains: q } },
              { city: { contains: q } },
              { state: { contains: q } },
              { address: { contains: q } },
            ],
          },
          take: 5,
        }),
      ]);

      grounds.forEach((g) => {
        if (g.latitude && g.longitude) {
          results.push({
            id: `ground_${g.id}`,
            name: g.name,
            address: g.address || `${g.city}, ${g.state}`,
            city: g.city || undefined,
            state: g.state || undefined,
            latitude: g.latitude,
            longitude: g.longitude,
            type: 'GROUND',
          });
        }
      });

      academies.forEach((a) => {
        if (a.latitude && a.longitude) {
          results.push({
            id: `academy_${a.id}`,
            name: a.academyName,
            address: a.address || `${a.city}, ${a.state}`,
            city: a.city || undefined,
            state: a.state || undefined,
            latitude: a.latitude,
            longitude: a.longitude,
            type: 'ACADEMY',
          });
        }
      });
    } catch (e) {
      this.logger.debug(`Prisma search query skipped/failed: ${e}`);
    }

    // 3. Query Google Places API if API key is provided
    const googleApiKey =
      this.configService.get<string>('GOOGLE_PLACES_SERVER_API_KEY') ||
      this.configService.get<string>('GOOGLE_MAPS_API_KEY');

    if (googleApiKey && googleApiKey.trim().length > 0 && googleApiKey !== 'YOUR_GOOGLE_PLACES_API_KEY_HERE') {
      try {
        const gUrl = `https://maps.googleapis.com/maps/api/place/textsearch/json?query=${encodeURIComponent(
          q,
        )}&region=in&key=${googleApiKey}`;
        const gRes = await fetch(gUrl, { signal: AbortSignal.timeout(2000) });
        if (gRes.ok) {
          const gData = await gRes.json();
          if (Array.isArray(gData.results)) {
            for (const item of gData.results) {
              const lat = item.geometry?.location?.lat;
              const lng = item.geometry?.location?.lng;
              if (lat && lng) {
                results.push({
                  id: `gplace_${item.place_id}`,
                  name: item.name,
                  address: item.formatted_address || item.name,
                  city: item.formatted_address?.split(',')?.slice(-3, -2)?.[0]?.trim(),
                  state: item.formatted_address?.split(',')?.slice(-2, -1)?.[0]?.trim(),
                  latitude: lat,
                  longitude: lng,
                  type: (item.types?.[0] || 'PLACE').toUpperCase(),
                });
              }
            }
          }
        }
      } catch (err) {
        this.logger.debug(`Google Places TextSearch error: ${err}`);
      }
    }

    // 4. Query OpenStreetMap Nominatim and Photon in parallel for fast Indian location results
    await Promise.allSettled([
      // Nominatim search
      (async () => {
        try {
          const url = `https://nominatim.openstreetmap.org/search?q=${encodeURIComponent(
            q,
          )}&countrycodes=in&format=json&addressdetails=1&limit=6`;
          const res = await fetch(url, {
            headers: { 'User-Agent': 'PlayxeraSports/1.0 (contact@playxera.com)' },
            signal: AbortSignal.timeout(1800),
          });
          if (res.ok) {
            const osmData = await res.json();
            if (Array.isArray(osmData)) {
              for (const item of osmData) {
                const lat = parseFloat(item.lat);
                const lng = parseFloat(item.lon);
                if (isNaN(lat) || isNaN(lng)) continue;

                const addr = item.address || {};
                const city =
                  addr.city ||
                  addr.town ||
                  addr.village ||
                  addr.state_district ||
                  addr.county ||
                  '';
                const state = addr.state || '';
                const rawName =
                  item.name ||
                  addr.amenity ||
                  addr.leisure ||
                  addr.building ||
                  item.display_name.split(',')[0].trim();

                results.push({
                  id: `osm_${item.place_id || Math.random()}`,
                  name: rawName,
                  address: item.display_name,
                  city: city || undefined,
                  state: state || undefined,
                  latitude: lat,
                  longitude: lng,
                  type: (item.type || 'LANDMARK').toUpperCase(),
                });
              }
            }
          }
        } catch (_) {}
      })(),

      // Photon fast search
      (async () => {
        try {
          const pUrl = `https://photon.komoot.io/api/?q=${encodeURIComponent(q)}&limit=6${
            userLat && userLng ? `&lat=${userLat}&lon=${userLng}` : ''
          }`;
          const pRes = await fetch(pUrl, { signal: AbortSignal.timeout(1800) });
          if (pRes.ok) {
            const pData = await pRes.json();
            if (Array.isArray(pData.features)) {
              for (const f of pData.features) {
                const coords = f.geometry?.coordinates;
                if (Array.isArray(coords) && coords.length >= 2) {
                  const lng = coords[0];
                  const lat = coords[1];
                  const props = f.properties || {};
                  const name = props.name || props.street || q;
                  const parts = [
                    props.street,
                    props.district,
                    props.city,
                    props.state,
                    props.country,
                  ].filter(Boolean);

                  results.push({
                    id: `photon_${props.osm_id || Math.random()}`,
                    name,
                    address: parts.join(', ') || name,
                    city: props.city || props.district || undefined,
                    state: props.state || undefined,
                    latitude: lat,
                    longitude: lng,
                    type: 'LOCATION',
                  });
                }
              }
            }
          }
        } catch (_) {}
      })(),
    ]);

    const finalResults = this.enrichWithDistance(results, userLat, userLng);
    this.searchCache.set(cacheKey, { data: finalResults, timestamp: Date.now() });

    // Cache management: drop if over 200 items
    if (this.searchCache.size > 200) {
      const oldestKey = this.searchCache.keys().next().value;
      if (oldestKey) this.searchCache.delete(oldestKey);
    }

    return finalResults;
  }

  private enrichWithDistance(
    items: LocationSearchResult[],
    userLat?: number,
    userLng?: number,
  ): LocationSearchResult[] {
    const unique: LocationSearchResult[] = [];
    const seen = new Set<string>();

    for (const r of items) {
      const key = `${r.latitude.toFixed(3)}_${r.longitude.toFixed(3)}`;
      if (!seen.has(key)) {
        seen.add(key);
        if (userLat !== undefined && userLng !== undefined) {
          const dist = this.calculateDistanceKm(userLat, userLng, r.latitude, r.longitude);
          r.distanceKm = Math.round(dist * 10) / 10;
          r.distanceText =
            r.distanceKm < 1 ? `${Math.round(r.distanceKm * 1000)} m` : `${r.distanceKm} km`;
        }
        unique.push(r);
      }
    }

    if (userLat !== undefined && userLng !== undefined) {
      unique.sort((a, b) => (a.distanceKm ?? 9999) - (b.distanceKm ?? 9999));
    }

    return unique.slice(0, 10);
  }

  async getStates() {
    try {
      const fs = await import('fs');
      const path = await import('path');
      const jsonPath = path.join(__dirname, '../common/data/india_locations.json');
      if (fs.existsSync(jsonPath)) {
        const raw = fs.readFileSync(jsonPath, 'utf-8');
        const parsed = JSON.parse(raw);
        return parsed.states.map((s: any) => s.name);
      }
    } catch (e) {
      this.logger.error('Failed to load states dataset', e);
    }
    return [];
  }

  async getDistricts(stateName: string) {
    try {
      const fs = await import('fs');
      const path = await import('path');
      const jsonPath = path.join(__dirname, '../common/data/india_locations.json');
      if (fs.existsSync(jsonPath)) {
        const raw = fs.readFileSync(jsonPath, 'utf-8');
        const parsed = JSON.parse(raw);
        const stateObj = parsed.states.find(
          (s: any) => s.name.toLowerCase() === stateName.trim().toLowerCase(),
        );
        return stateObj ? stateObj.districts : [];
      }
    } catch (e) {
      this.logger.error(`Failed to load districts for state ${stateName}`, e);
    }
    return [];
  }

  async reverseGeocode(latitude: number, longitude: number) {
    const nearbyGround = await this.prisma.ground.findFirst({
      where: {
        latitude: { gte: latitude - 0.5, lte: latitude + 0.5 },
        longitude: { gte: longitude - 0.5, lte: longitude + 0.5 },
      },
    });

    return {
      latitude,
      longitude,
      displayName: nearbyGround?.address || `Coordinates (${latitude.toFixed(4)}, ${longitude.toFixed(4)})`,
      city: nearbyGround?.city || null,
      state: nearbyGround?.state || null,
      country: nearbyGround?.country || 'India',
      attribution: '© OpenStreetMap contributors',
    };
  }

  calculateRoute(
    originLat: number,
    originLng: number,
    destLat: number,
    destLng: number,
    mode: 'driving' | 'two_wheeler' | 'walking' = 'driving',
  ) {
    if (isNaN(originLat) || isNaN(originLng) || isNaN(destLat) || isNaN(destLng)) {
      throw new BadRequestException('Valid origin and destination coordinates are required');
    }

    const directKm = this.calculateDistanceKm(originLat, originLng, destLat, destLng);
    const roadMultiplier = mode === 'walking' ? 1.15 : 1.3;
    const distanceKm = Math.round(directKm * roadMultiplier * 10) / 10;

    let speedKmH = 30;
    if (mode === 'two_wheeler') speedKmH = 35;
    if (mode === 'walking') speedKmH = 4.5;

    const durationHours = distanceKm / speedKmH;
    const durationMinutes = Math.max(1, Math.round(durationHours * 60));

    const points: Array<[number, number]> = [];
    const steps = 12;
    for (let i = 0; i <= steps; i++) {
      const frac = i / steps;
      const curveOffset = Math.sin(frac * Math.PI) * 0.0015 * (i % 2 === 0 ? 1 : -1);
      const lat = originLat + (destLat - originLat) * frac + curveOffset;
      const lng = originLng + (destLng - originLng) * frac + curveOffset;
      points.push([Math.round(lat * 100000) / 100000, Math.round(lng * 100000) / 100000]);
    }

    const distanceText = distanceKm < 1 ? `${Math.round(distanceKm * 1000)} m` : `${distanceKm} km`;
    const durationText = durationMinutes < 60
      ? `${durationMinutes} min`
      : `${Math.floor(durationMinutes / 60)}h ${durationMinutes % 60}m`;

    const gmapsMode = mode === 'two_wheeler' ? 'two_wheeler' : mode === 'walking' ? 'walking' : 'driving';
    const googleMapsUrl = `https://www.google.com/maps/dir/?api=1&origin=${originLat},${originLng}&destination=${destLat},${destLng}&travelmode=${gmapsMode}`;

    return {
      origin: { latitude: originLat, longitude: originLng },
      destination: { latitude: destLat, longitude: destLng },
      mode,
      distanceKm,
      distanceText,
      durationMinutes,
      durationText,
      trafficStatus: 'NORMAL',
      polyline: points,
      googleMapsUrl,
    };
  }

  private calculateDistanceKm(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const p = 0.017453292519943295;
    const a =
      0.5 -
      Math.cos((lat2 - lat1) * p) / 2 +
      (Math.cos(lat1 * p) * Math.cos(lat2 * p) * (1 - Math.cos((lon2 - lon1) * p))) / 2;
    return 12742 * Math.asin(Math.sqrt(a));
  }
}
