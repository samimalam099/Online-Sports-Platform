import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class AdminDashboardService {
  constructor(private readonly prisma: PrismaService) {}

  async getDashboardStats() {
    const [
      totalUsers,
      totalPlayers,
      totalOrganizers,
      totalCoaches,
      totalAcademies,
      totalSports,
      totalMatches,
      totalTournaments,
      pendingAcademies,
      pendingCoaches,
      activeUsers,
    ] = await Promise.all([
      this.prisma.user.count(),
      this.prisma.playerProfile.count(),
      this.prisma.organizerProfile.count(),
      this.prisma.coachProfile.count(),
      this.prisma.academy.count(),
      this.prisma.sport.count(),
      this.prisma.match.count(),
      this.prisma.tournament.count(),
      this.prisma.academy.count({ where: { verificationStatus: 'PENDING' } }),
      this.prisma.coachProfile.count({ where: { verificationStatus: 'PENDING' } }),
      this.prisma.user.count({ where: { isActive: true } }),
    ]);

    const recentUsers = await this.prisma.user.findMany({
      take: 5,
      orderBy: { createdAt: 'desc' },
      select: {
        id: true,
        name: true,
        email: true,
        mobile: true,
        role: true,
        createdAt: true,
      },
    });

    return {
      overview: {
        totalUsers,
        totalPlayers,
        totalOrganizers,
        totalCoaches,
        totalAcademies,
        totalSports,
        totalMatches,
        totalTournaments,
        pendingVerificationRequests: pendingAcademies + pendingCoaches,
        activeUsers,
      },
      recentUsers,
    };
  }

  async getDashboardAnalytics() {
    // 1. Role distribution
    const [players, organizers, coaches, admins] = await Promise.all([
      this.prisma.user.count({ where: { role: 'PLAYER' } }),
      this.prisma.user.count({ where: { role: 'ORGANIZER' } }),
      this.prisma.user.count({ where: { role: 'COACH' } }),
      this.prisma.user.count({ where: { role: 'ADMIN' } }),
    ]);

    // 2. Match Status Distribution
    const matchStatuses = await this.prisma.match.groupBy({
      by: ['status'],
      _count: { status: true },
    });

    // 3. Tournament Status Distribution
    const tournamentStatuses = await this.prisma.tournament.groupBy({
      by: ['status'],
      _count: { status: true },
    });

    // 4. Academy Verification Distribution
    const academyStatuses = await this.prisma.academy.groupBy({
      by: ['verificationStatus'],
      _count: { verificationStatus: true },
    });

    return {
      roleDistribution: [
        { name: 'Players', value: players },
        { name: 'Organizers', value: organizers },
        { name: 'Coaches', value: coaches },
        { name: 'Admins', value: admins },
      ],
      matchDistribution: matchStatuses.map((m) => ({
        status: m.status,
        count: m._count.status,
      })),
      tournamentDistribution: tournamentStatuses.map((t) => ({
        status: t.status,
        count: t._count.status,
      })),
      academyDistribution: academyStatuses.map((a) => ({
        status: a.verificationStatus,
        count: a._count.verificationStatus,
      })),
    };
  }
}
