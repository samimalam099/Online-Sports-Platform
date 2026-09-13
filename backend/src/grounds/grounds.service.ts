import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class GroundsService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll(query?: { city?: string; groundType?: string; search?: string }) {
    const where: any = { isActive: true };

    if (query?.city) {
      where.city = { contains: query.city };
    }

    if (query?.groundType) {
      where.groundType = query.groundType.toUpperCase();
    }

    if (query?.search) {
      where.OR = [
        { name: { contains: query.search } },
        { address: { contains: query.search } },
        { city: { contains: query.search } },
      ];
    }

    const grounds = await this.prisma.ground.findMany({
      where,
      orderBy: { createdAt: 'desc' },
    });

    return grounds;
  }

  async findOne(id: String) {
    const ground = await this.prisma.ground.findUnique({
      where: { id: id as string },
    });

    if (!ground) {
      throw new NotFoundException(`Ground with ID ${id} not found`);
    }

    return ground;
  }

  async create(data: any) {
    const slug = data.name.toLowerCase().replace(/[^a-z0-9]+/g, '-') + '-' + Date.now();
    return this.prisma.ground.create({
      data: {
        name: data.name,
        slug,
        city: data.city || 'Mumbai',
        state: data.state || 'Maharashtra',
        address: data.address || '',
        groundType: data.groundType || 'OUTDOOR',
        pricePerHour: data.pricePerHour ? parseFloat(data.pricePerHour) : 500,
        description: data.description || '',
        facilities: data.facilities || ['Lighting', 'Parking', 'Changing Room'],
        images: data.images || [],
        isActive: data.isActive !== undefined ? data.isActive : true,
      },
    });
  }

  async update(id: string, data: any) {
    await this.findOne(id);
    return this.prisma.ground.update({
      where: { id },
      data,
    });
  }

  async remove(id: string) {
    await this.findOne(id);
    return this.prisma.ground.delete({
      where: { id },
    });
  }
}
