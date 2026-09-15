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

  async reverseGeocode(latitude: number, longitude: number) {
    return {
      latitude,
      longitude,
      displayName: `Location at ${latitude.toFixed(4)}, ${longitude.toFixed(4)}`,
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      attribution: '© OpenStreetMap contributors',
    };
  }
}
