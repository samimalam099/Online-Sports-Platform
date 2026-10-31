import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class AdminDashboardService {
  constructor(private readonly prisma: PrismaService) {}

  async getDashboardStats() {
    const startOfToday = new Date();
    startOfToday.setHours(0, 0, 0, 0);

    const [
      totalUsers,
      totalPlayers,
      totalOrganizers,
      totalCoaches,
      totalAcademies,
      totalSports,
      totalMatches,
      totalTournaments,
      totalVenues,
      totalOrders,
      pendingAcademies,
      pendingCoaches,
      activeUsers,
      newRegistrations,
      tournamentRevenue,
      bookingRevenue,
      orderRevenue,
      walletSpendRevenue,
    ] = await Promise.all([
      this.prisma.user.count(),
      this.prisma.playerProfile.count(),
      this.prisma.organizerProfile.count(),
      this.prisma.coachProfile.count(),
      this.prisma.academy.count(),
      this.prisma.sport.count(),
      this.prisma.match.count(),
      this.prisma.tournament.count(),
      this.prisma.ground.count(),
      this.prisma.order.count(),
      this.prisma.academy.count({ where: { verificationStatus: 'PENDING' } }),
      this.prisma.coachProfile.count({ where: { verificationStatus: 'PENDING' } }),
      this.prisma.user.count({ where: { isActive: true } }),
      this.prisma.user.count({ where: { createdAt: { gte: startOfToday } } }),
      this.prisma.tournamentRegistration.aggregate({
        where: { paymentStatus: 'PAID' },
        _sum: { paymentAmount: true },
      }),
      this.prisma.booking.aggregate({
        where: { status: 'CONFIRMED' },
        _sum: { amount: true },
      }),
      this.prisma.order.aggregate({
        where: { paymentStatus: 'PAID' },
        _sum: { totalAmount: true },
      }),
      this.prisma.wallet.aggregate({
        _sum: { totalSpent: true },
      }),
    ]);

    const totalRevenue =
      (tournamentRevenue._sum.paymentAmount || 0) +
      (bookingRevenue._sum.amount || 0) +
      (orderRevenue._sum.totalAmount || 0) +
      (walletSpendRevenue._sum.totalSpent || 0);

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
        totalVenues,
        totalOrders,
        newRegistrations,
        totalRevenue,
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
