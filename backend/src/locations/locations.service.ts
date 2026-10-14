import { Injectable, Logger, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class LocationsService {
  private readonly logger = new Logger(LocationsService.name);

  constructor(private readonly prisma: PrismaService) {}

  async searchLocation(query: string) {
    const q = query.trim();
    if (!q) return [];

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

    const results: Array<{
      name: string;
      address: string;
      latitude: number;
      longitude: number;
      type: string;
    }> = [];

    grounds.forEach((g) => {
      if (g.latitude && g.longitude) {
        results.push({
          name: g.name,
          address: g.address || `${g.city}, ${g.state}`,
          latitude: g.latitude,
          longitude: g.longitude,
          type: 'GROUND',
        });
      }
    });

    academies.forEach((a) => {
      if (a.latitude && a.longitude) {
        results.push({
          name: a.academyName,
          address: a.address || `${a.city}, ${a.state}`,
          latitude: a.latitude,
          longitude: a.longitude,
          type: 'ACADEMY',
        });
      }
    });

    return results;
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
