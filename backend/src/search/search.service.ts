import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

export type SearchCategory =
  | 'all'
  | 'sports'
  | 'grounds'
  | 'academies'
  | 'coaches'
  | 'matches'
  | 'tournaments'
  | 'products';

@Injectable()
export class SearchService {
  constructor(private readonly prisma: PrismaService) {}

  async search(params: {
    q?: string;
    category?: string;
    city?: string;
    page?: number;
    limit?: number;
  }) {
    const q = (params.q || '').trim();
    const city = (params.city || '').trim();
    const category = (params.category || 'all').toLowerCase() as SearchCategory;
    const page = Math.max(1, Number(params.page) || 1);
    const limit = Math.min(25, Math.max(1, Number(params.limit) || 10));
    const skip = (page - 1) * limit;

    if (!q && !city) {
      return {
        query: q,
        category,
        city: city || null,
        page,
        limit,
        results: {
          sports: [],
          grounds: [],
          academies: [],
          coaches: [],
          matches: [],
          tournaments: [],
          products: [],
        },
        totals: {
          sports: 0,
          grounds: 0,
          academies: 0,
          coaches: 0,
          matches: 0,
          tournaments: 0,
          products: 0,
          total: 0,
        },
      };
    }

    const want = (cat: SearchCategory) =>
      category === 'all' || category === cat;

    const [
      sports,
      grounds,
      academies,
      coaches,
      matches,
      tournaments,
      products,
    ] = await Promise.all([
      want('sports') ? this.searchSports(q, skip, limit) : Promise.resolve({ items: [], total: 0 }),
      want('grounds') ? this.searchGrounds(q, city, skip, limit) : Promise.resolve({ items: [], total: 0 }),
      want('academies') ? this.searchAcademies(q, city, skip, limit) : Promise.resolve({ items: [], total: 0 }),
      want('coaches') ? this.searchCoaches(q, city, skip, limit) : Promise.resolve({ items: [], total: 0 }),
      want('matches') ? this.searchMatches(q, city, skip, limit) : Promise.resolve({ items: [], total: 0 }),
      want('tournaments') ? this.searchTournaments(q, city, skip, limit) : Promise.resolve({ items: [], total: 0 }),
      want('products') ? this.searchProducts(q, skip, limit) : Promise.resolve({ items: [], total: 0 }),
    ]);

    const total =
      sports.total +
      grounds.total +
      academies.total +
      coaches.total +
      matches.total +
      tournaments.total +
      products.total;

    return {
      query: q,
      category,
      city: city || null,
      page,
      limit,
      results: {
        sports: sports.items,
        grounds: grounds.items,
        academies: academies.items,
        coaches: coaches.items,
        matches: matches.items,
        tournaments: tournaments.items,
        products: products.items,
      },
      totals: {
        sports: sports.total,
        grounds: grounds.total,
        academies: academies.total,
        coaches: coaches.total,
        matches: matches.total,
        tournaments: tournaments.total,
        products: products.total,
        total,
      },
    };
  }

  private async searchSports(q: string, skip: number, take: number) {
    const where: any = { isActive: true };
    if (q) {
      where.OR = [
        { name: { contains: q } },
        { description: { contains: q } },
      ];
    }
    const [items, total] = await Promise.all([
      this.prisma.sport.findMany({
        where,
        skip,
        take,
        orderBy: { name: 'asc' },
        select: {
          id: true,
          name: true,
          slug: true,
          description: true,
          icon: true,
          imageUrl: true,
          isTeamSport: true,
        },
      }),
      this.prisma.sport.count({ where }),
    ]);
    return { items, total };
  }

  private async searchGrounds(
    q: string,
    city: string,
    skip: number,
    take: number,
  ) {
    const where: any = { suspendedAt: null };
    if (city) where.city = { contains: city };
    if (q) {
      where.OR = [
        { name: { contains: q } },
        { city: { contains: q } },
        { address: { contains: q } },
        { groundType: { contains: q } },
      ];
    }
    const [items, total] = await Promise.all([
      this.prisma.ground.findMany({
        where,
        skip,
        take,
        orderBy: { name: 'asc' },
        select: {
          id: true,
          name: true,
          slug: true,
          city: true,
          state: true,
          address: true,
          groundType: true,
          pricePerHour: true,
          isVerified: true,
          images: true,
        },
      }),
      this.prisma.ground.count({ where }),
    ]);
    return { items, total };
  }

  private async searchAcademies(
    q: string,
    city: string,
    skip: number,
    take: number,
  ) {
    const where: any = { isActive: true };
    if (city) where.city = { contains: city };
    if (q) {
      where.OR = [
        { academyName: { contains: q } },
        { city: { contains: q } },
        { description: { contains: q } },
      ];
    }
    const [items, total] = await Promise.all([
      this.prisma.academy.findMany({
        where,
        skip,
        take,
        orderBy: { academyName: 'asc' },
        select: {
          id: true,
          academyName: true,
          slug: true,
          city: true,
          state: true,
          address: true,
          logoUrl: true,
          isVerified: true,
        },
      }),
      this.prisma.academy.count({ where }),
    ]);
    return { items, total };
  }

  private async searchCoaches(
    q: string,
    city: string,
    skip: number,
    take: number,
  ) {
    const where: any = { isAvailable: true };
    if (city) where.city = { contains: city };
    if (q) {
      where.OR = [
        { specialization: { contains: q } },
        { city: { contains: q } },
        { bio: { contains: q } },
        { user: { name: { contains: q } } },
      ];
    }
    const [items, total] = await Promise.all([
      this.prisma.coachProfile.findMany({
        where,
        skip,
        take,
        orderBy: { ratingAverage: 'desc' },
        select: {
          id: true,
          userId: true,
          specialization: true,
          city: true,
          state: true,
          hourlyRate: true,
          ratingAverage: true,
          totalReviews: true,
          profileImageUrl: true,
          user: { select: { name: true } },
        },
      }),
      this.prisma.coachProfile.count({ where }),
    ]);
    return { items, total };
  }

  private async searchMatches(
    q: string,
    city: string,
    skip: number,
    take: number,
  ) {
    const where: any = {};
    if (city) where.city = { contains: city };
    if (q) {
      where.OR = [
        { title: { contains: q } },
        { venue: { contains: q } },
        { city: { contains: q } },
      ];
    }
    const [items, total] = await Promise.all([
      this.prisma.match.findMany({
        where,
        skip,
        take,
        orderBy: { scheduledAt: 'desc' },
        select: {
          id: true,
          title: true,
          matchType: true,
          venue: true,
          city: true,
          scheduledAt: true,
          status: true,
          sport: { select: { id: true, name: true } },
        },
      }),
      this.prisma.match.count({ where }),
    ]);
    return { items, total };
  }

  private async searchTournaments(
    q: string,
    city: string,
    skip: number,
    take: number,
  ) {
    const where: any = {};
    if (city) where.city = { contains: city };
    if (q) {
      where.OR = [
        { name: { contains: q } },
        { location: { contains: q } },
        { city: { contains: q } },
      ];
    }
    const [items, total] = await Promise.all([
      this.prisma.tournament.findMany({
        where,
        skip,
        take,
        orderBy: { startDate: 'desc' },
        select: {
          id: true,
          name: true,
          slug: true,
          location: true,
          city: true,
          startDate: true,
          endDate: true,
          entryFee: true,
          status: true,
          logo: true,
          sport: { select: { id: true, name: true } },
        },
      }),
      this.prisma.tournament.count({ where }),
    ]);
    return { items, total };
  }

  private async searchProducts(q: string, skip: number, take: number) {
    const where: any = { status: 'ACTIVE' };
    if (q) {
      where.OR = [
        { name: { contains: q } },
        { category: { contains: q } },
        { brand: { contains: q } },
      ];
    }
    const [items, total] = await Promise.all([
      this.prisma.product.findMany({
        where,
        skip,
        take,
        orderBy: { createdAt: 'desc' },
        select: {
          id: true,
          name: true,
          slug: true,
          category: true,
          brand: true,
          price: true,
          originalPrice: true,
          imageUrl: true,
          stock: true,
          rating: true,
          reviewCount: true,
        },
      }),
      this.prisma.product.count({ where }),
    ]);
    return { items, total };
  }
}
