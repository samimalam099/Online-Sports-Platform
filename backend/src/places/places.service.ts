import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PrismaService } from '../prisma/prisma.service';

export interface NearbyPlaceDto {
  placeId: string;
  name: string;
  category: string;
  address: string;
  city?: string;
  state?: string;
  latitude: number;
  longitude: number;
  rating?: number | null;
  ratingCount?: number | null;
  openNow?: boolean | null;
  supportedSports: string[];
  isPlayxeraVerified: boolean;
  source: 'google_places' | 'playxera_database';
  pricePerHour?: number;
  distanceKm: number;
}

@Injectable()
export class PlacesService {
  private readonly logger = new Logger(PlacesService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly configService: ConfigService,
  ) {}

  private calculateDistanceKm(
    lat1: number,
    lon1: number,
    lat2: number,
    lon2: number,
  ): number {
    const p = 0.017453292519943295;
    const a =
      0.5 -
      Math.cos((lat2 - lat1) * p) / 2 +
      (Math.cos(lat1 * p) * Math.cos(lat2 * p) * (1 - Math.cos((lon2 - lon1) * p))) / 2;
    return Math.round(12742 * Math.asin(Math.sqrt(a)) * 10) / 10;
  }

  private getSportKeywords(sport?: string): string[] {
    const s = (sport || '').toLowerCase().trim();
    if (s.includes('cricket')) {
      return ['cricket ground', 'cricket academy', 'cricket nets'];
    }
    if (s.includes('football') || s.includes('soccer')) {
      return ['football ground', 'football turf', 'football academy'];
    }
    if (s.includes('tennis')) {
      return ['tennis court', 'tennis academy', 'tennis club'];
    }
    if (s.includes('badminton')) {
      return ['badminton court', 'badminton academy', 'shuttle court'];
    }
    if (s.includes('basketball')) {
      return ['basketball court', 'basketball academy'];
    }
    if (s.includes('volleyball')) {
      return ['volleyball court', 'volleyball ground'];
    }
    if (s.includes('hockey')) {
      return ['hockey ground', 'hockey academy'];
    }
    if (s.includes('table tennis')) {
      return ['table tennis club', 'table tennis hall'];
    }
    return ['sports ground', 'sports academy', 'sports complex', 'sports turf'];
  }

  async findNearby(query: {
    latitude: number;
    longitude: number;
    radius?: number;
    sport?: string;
    keyword?: string;
  }): Promise<NearbyPlaceDto[]> {
    const userLat = Number(query.latitude) || 26.892;
    const userLng = Number(query.longitude) || 75.805;
    const radiusKm = Number(query.radius) || 5;
    const radiusMeters = radiusKm * 1000;
    const selectedSport = query.sport;

    const apiKey = this.configService.get<string>('GOOGLE_PLACES_SERVER_API_KEY');

    // 1. Fetch Playxera Database Grounds & Academies
    const [dbGrounds, dbAcademies] = await Promise.all([
      this.prisma.ground.findMany({ where: { isActive: true } }),
      this.prisma.academy.findMany({ where: { isActive: true } }),
    ]);

    const results: NearbyPlaceDto[] = [];
    const seenPlaceIds = new Set<string>();

    // Process Playxera Ground Records
    dbGrounds.forEach((g) => {
      if (g.latitude !== null && g.longitude !== null) {
        const dist = this.calculateDistanceKm(userLat, userLng, g.latitude, g.longitude);
        if (dist <= radiusKm) {
          const id = g.googlePlaceId || `db_ground_${g.id}`;
          seenPlaceIds.add(id);
          results.push({
            placeId: id,
            name: g.name,
            category: g.groundType === 'INDOOR' ? 'Indoor Sports Ground' : 'Sports Ground',
            address: g.address || `${g.city}, ${g.state}`,
            city: g.city || 'Jaipur',
            state: g.state || 'Rajasthan',
            latitude: g.latitude,
            longitude: g.longitude,
            rating: g.ratingFloat || 4.5,
            ratingCount: 24,
            openNow: true,
            supportedSports: [selectedSport || 'Cricket', 'Football'],
            isPlayxeraVerified: g.isVerified ?? true,
            source: 'playxera_database',
            pricePerHour: g.pricePerHour,
            distanceKm: dist,
          });
        }
      }
    });

    // Process Playxera Academy Records
    dbAcademies.forEach((a) => {
      if (a.latitude !== null && a.longitude !== null) {
        const dist = this.calculateDistanceKm(userLat, userLng, a.latitude, a.longitude);
        if (dist <= radiusKm) {
          const id = a.googlePlaceId || `db_academy_${a.id}`;
          if (!seenPlaceIds.has(id)) {
            seenPlaceIds.add(id);
            results.push({
              placeId: id,
              name: a.academyName,
              category: 'Sports Academy',
              address: a.address || `${a.city}, ${a.state}`,
              city: a.city || 'Jaipur',
              state: a.state || 'Rajasthan',
              latitude: a.latitude,
              longitude: a.longitude,
              rating: a.ratingFloat || 4.8,
              ratingCount: 38,
              openNow: true,
              supportedSports: [selectedSport || 'Badminton', 'Tennis'],
              isPlayxeraVerified: a.isVerified ?? true,
              source: 'playxera_database',
              distanceKm: dist,
            });
          }
        }
      }
    });

    // 2. Query Google Places API (if API Key is configured)
    if (apiKey && apiKey.trim().length > 0 && apiKey !== 'YOUR_GOOGLE_PLACES_API_KEY_HERE') {
      try {
        const keywords = this.getSportKeywords(selectedSport);
        const searchKeyword = query.keyword || keywords[0];

        const url = `https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=${userLat},${userLng}&radius=${radiusMeters}&keyword=${encodeURIComponent(
          searchKeyword,
        )}&key=${apiKey}`;

        const res = await fetch(url);
        if (res.ok) {
          const json = await res.json();
          if (json.results && Array.isArray(json.results)) {
            json.results.forEach((place: any) => {
              const placeId = place.place_id || `gplace_${Date.now()}`;
              if (!seenPlaceIds.has(placeId)) {
                seenPlaceIds.add(placeId);
                const lat = place.geometry?.location?.lat ?? userLat;
                const lng = place.geometry?.location?.lng ?? userLng;
                const dist = this.calculateDistanceKm(userLat, userLng, lat, lng);

                results.push({
                  placeId,
                  name: place.name || 'Sports Facility',
                  category: 'Discovered Sports Ground',
                  address: place.vicinity || 'Nearby Location',
                  latitude: lat,
                  longitude: lng,
                  rating: place.rating || null,
                  ratingCount: place.user_ratings_total || null,
                  openNow: place.opening_hours?.open_now ?? null,
                  supportedSports: [selectedSport || 'General Sports'],
                  isPlayxeraVerified: false,
                  source: 'google_places',
                  distanceKm: dist,
                });
              }
            });
          }
        }
      } catch (err) {
        this.logger.warn(`Google Places API query skipped or failed: ${err}`);
      }
    }

    // Sort results by distance ascending
    results.sort((a, b) => a.distanceKm - b.distanceKm);

    return results;
  }
}
