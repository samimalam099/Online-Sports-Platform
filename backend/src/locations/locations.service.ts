import { Injectable, Logger } from '@nestjs/common';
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
}
