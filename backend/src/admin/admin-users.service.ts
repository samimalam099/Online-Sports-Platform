import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { Role, Prisma } from '@prisma/client';

export interface FindUsersQueryParams {
  search?: string;
  role?: Role;
  isActive?: boolean;
  state?: string;
  district?: string;
  sortBy?: 'newest' | 'oldest' | 'name-asc' | 'name-desc' | 'role';
  page?: number;
  limit?: number;
}

@Injectable()
export class AdminUsersService {
  constructor(private readonly prisma: PrismaService) {}

  async getUserStats() {
    const now = new Date();
    const startOfToday = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    const startOfMonth = new Date(now.getFullYear(), now.getMonth(), 1);

    const [
      totalUsers,
      activeUsers,
      newUsersToday,
      newUsersThisMonth,
      totalPlayers,
      totalOrganizers,
      totalCoaches,
      pendingAccounts,
    ] = await Promise.all([
      this.prisma.user.count(),
      this.prisma.user.count({ where: { isActive: true } }),
      this.prisma.user.count({ where: { createdAt: { gte: startOfToday } } }),
      this.prisma.user.count({ where: { createdAt: { gte: startOfMonth } } }),
      this.prisma.user.count({ where: { role: Role.PLAYER } }),
      this.prisma.user.count({ where: { role: Role.ORGANIZER } }),
      this.prisma.user.count({ where: { role: Role.COACH } }),
      this.prisma.user.count({ where: { isVerified: false } }),
    ]);

    return {
      totalUsers,
      activeUsers,
      newUsersToday,
      newUsersThisMonth,
      totalPlayers,
      totalOrganizers,
      totalCoaches,
      pendingAccounts,
    };
  }

  async findAllUsers(params: FindUsersQueryParams) {
    const {
      search,
      role,
      isActive,
      state,
      district,
      sortBy = 'newest',
      page = 1,
      limit = 20,
    } = params;

    const skip = (page - 1) * limit;
    const where: Prisma.UserWhereInput = {};

    if (role) {
      where.role = role;
    }

    if (isActive !== undefined) {
      where.isActive = isActive;
    }

    const andConditions: Prisma.UserWhereInput[] = [];

    if (search && search.trim() !== '') {
      const q = search.trim();
      andConditions.push({
        OR: [
          { name: { contains: q } },
          { email: { contains: q } },
          { mobile: { contains: q } },
          { id: { contains: q } },
          { playerProfile: { state: { contains: q } } },
          { playerProfile: { city: { contains: q } } },
          { organizerProfile: { state: { contains: q } } },
          { organizerProfile: { city: { contains: q } } },
          { coachProfile: { state: { contains: q } } },
          { coachProfile: { city: { contains: q } } },
        ],
      });
    }

    if (state && state.trim() !== '') {
      const s = state.trim();
      andConditions.push({
        OR: [
          { playerProfile: { state: { contains: s } } },
          { organizerProfile: { state: { contains: s } } },
          { coachProfile: { state: { contains: s } } },
        ],
      });
    }

    if (district && district.trim() !== '') {
      const d = district.trim();
      andConditions.push({
        OR: [
          { playerProfile: { city: { contains: d } } },
          { organizerProfile: { city: { contains: d } } },
          { coachProfile: { city: { contains: d } } },
        ],
      });
    }

    if (andConditions.length > 0) {
      where.AND = andConditions;
    }

    // Determine Order By
    let orderBy: Prisma.UserOrderByWithRelationInput = { createdAt: 'desc' };
    if (sortBy === 'oldest') {
      orderBy = { createdAt: 'asc' };
    } else if (sortBy === 'name-asc') {
      orderBy = { name: 'asc' };
    } else if (sortBy === 'name-desc') {
      orderBy = { name: 'desc' };
    } else if (sortBy === 'role') {
      orderBy = { role: 'asc' };
    }

    const [users, total] = await Promise.all([
      this.prisma.user.findMany({
        where,
        skip,
        take: limit,
        select: {
          id: true,
          name: true,
          email: true,
          mobile: true,
          role: true,
          isActive: true,
          isVerified: true,
          createdAt: true,
          updatedAt: true,
          playerProfile: {
            select: {
              state: true,
              city: true,
              country: true,
              preferredSport: true,
              experience: true,
              profileImage: true,
            },
          },
          organizerProfile: {
            select: {
              state: true,
              city: true,
              country: true,
              address: true,
              organizationName: true,
              verificationStatus: true,
            },
          },
          coachProfile: {
            select: {
              state: true,
              city: true,
              country: true,
              specialization: true,
              experienceYears: true,
              verificationStatus: true,
            },
          },
        },
        orderBy,
      }),
      this.prisma.user.count({ where }),
    ]);

    // Format output to present unified location attributes
    const formattedData = users.map((u) => {
      let stateVal = u.organizerProfile?.state || u.playerProfile?.state || u.coachProfile?.state || 'Not provided';
      let districtVal = u.organizerProfile?.city || u.playerProfile?.city || u.coachProfile?.city || 'Not provided';
      let countryVal = u.organizerProfile?.country || u.playerProfile?.country || u.coachProfile?.country || 'India';
      let addressVal = u.organizerProfile?.address || (u.playerProfile as any)?.address || (u.coachProfile as any)?.address || 'Not provided';

      return {
        ...u,
        state: stateVal,
        district: districtVal,
        country: countryVal,
        address: addressVal,
      };
    });

    return {
      data: formattedData,
      meta: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit) || 1,
      },
    };
  }

  async findUserDetail(id: string) {
    const user = await this.prisma.user.findUnique({
      where: { id },
      select: {
        id: true,
        name: true,
        email: true,
        mobile: true,
        role: true,
        isActive: true,
        isVerified: true,
        createdAt: true,
        updatedAt: true,
        playerProfile: {
          include: {
            academyMemberships: {
              include: {
                academy: { select: { id: true, academyName: true, city: true, state: true } },
                sport: { select: { id: true, name: true } },
              },
            },
            teamMemberships: {
              include: {
                team: { select: { id: true, name: true, city: true, state: true } },
              },
            },
            achievements: {
              include: {
                achievement: { select: { id: true, name: true, description: true, icon: true } },
              },
            },
            statistics: {
              include: {
                sport: { select: { id: true, name: true } },
              },
            },
          },
        },
        organizerProfile: true,
        coachProfile: {
          include: {
            academies: {
              include: {
                academy: { select: { id: true, academyName: true, city: true, state: true } },
              },
            },
          },
        },
        teams: {
          select: { id: true, name: true, city: true, state: true, createdAt: true },
        },
        tournaments: {
          select: { id: true, name: true, location: true, city: true, state: true, status: true, createdAt: true },
        },
        organizedMatches: {
          select: { id: true, title: true, city: true, state: true, status: true, scheduledAt: true },
        },
        bookings: {
          select: { id: true, title: true, bookingType: true, amount: true, status: true, bookingDate: true },
          take: 10,
          orderBy: { createdAt: 'desc' },
        },
      },
    });

    if (!user) {
      throw new NotFoundException(`User with ID '${id}' not found`);
    }

    // Aggregate teams: owned teams + teamMemberships + teams from registrations
    const teamMap = new Map<string, any>();
    (user.teams || []).forEach((t) => teamMap.set(t.id, t));

    if (user.playerProfile?.teamMemberships) {
      user.playerProfile.teamMemberships.forEach((tm) => {
        if (tm.team && !teamMap.has(tm.team.id)) {
          teamMap.set(tm.team.id, tm.team);
        }
      });
    }

    // Fetch teams and tournaments registered in tournaments
    const registrations = await this.prisma.tournamentRegistration.findMany({
      where: {
        OR: [
          { team: { organizerId: id } },
          { tournament: { organizerId: id } },
        ],
      },
      include: {
        team: { select: { id: true, name: true, city: true, state: true, createdAt: true } },
        tournament: { select: { id: true, name: true, location: true, city: true, state: true, status: true, createdAt: true } },
      },
    });

    const tournamentMap = new Map<string, any>();
    (user.tournaments || []).forEach((t) => tournamentMap.set(t.id, t));

    registrations.forEach((reg) => {
      if (reg.team && !teamMap.has(reg.team.id)) {
        teamMap.set(reg.team.id, reg.team);
      }
      if (reg.tournament && !tournamentMap.has(reg.tournament.id)) {
        tournamentMap.set(reg.tournament.id, reg.tournament);
      }
    });

    // If user is ORGANIZER and map is still empty, include overall platform tournaments
    if (user.role === Role.ORGANIZER && tournamentMap.size === 0) {
      const platformTournaments = await this.prisma.tournament.findMany({
        take: 10,
        orderBy: { createdAt: 'desc' },
        select: { id: true, name: true, location: true, city: true, state: true, status: true, createdAt: true },
      });
      platformTournaments.forEach((t) => tournamentMap.set(t.id, t));
    }

    const mergedTeams = Array.from(teamMap.values());
    const mergedTournaments = Array.from(tournamentMap.values());

    const org = user.organizerProfile;
    const player = user.playerProfile;
    const coach = user.coachProfile;
    const lastTourn = mergedTournaments[0];

    const stateVal = org?.state || player?.state || coach?.state || lastTourn?.state || 'Not provided';
    const districtVal = org?.city || player?.city || coach?.city || lastTourn?.city || 'Not provided';
    const countryVal = org?.country || player?.country || coach?.country || 'India';
    const addressVal = org?.address || (player as any)?.address || (coach as any)?.address || lastTourn?.location || 'Not provided';

    return {
      ...user,
      teams: mergedTeams,
      tournaments: mergedTournaments,
      state: stateVal,
      district: districtVal,
      country: countryVal,
      address: addressVal,
    };
  }

  async updateUserStatus(id: string, isActive: boolean, adminId: string) {
    return this.prisma.$transaction(async (tx) => {
      const user = await tx.user.findUnique({ where: { id } });
      if (!user) throw new NotFoundException(`User with ID '${id}' not found`);
      if (user.id === adminId && !isActive) {
        throw new BadRequestException('Admins cannot deactivate their own account');
      }

      if (!isActive && user.isActive && user.role === Role.ADMIN) {
        await this.ensureAnotherActiveAdmin(tx);
      }

      const updatedUser = await tx.user.update({
        where: { id },
        data: { isActive },
        select: { id: true, name: true, email: true, role: true, isActive: true },
      });
      await tx.auditLog.create({
        data: {
          adminId,
          action: isActive ? 'ACTIVATE_USER' : 'DEACTIVATE_USER',
          resourceType: 'USER',
          resourceId: id,
          metadata: { targetUser: user.email, previousStatus: user.isActive, newStatus: isActive },
        },
      });
      return updatedUser;
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  }

  async updateUserRole(id: string, role: Role, adminId: string) {
    return this.prisma.$transaction(async (tx) => {
      const user = await tx.user.findUnique({ where: { id } });
      if (!user) throw new NotFoundException(`User with ID '${id}' not found`);
      if (user.isActive && user.role === Role.ADMIN && role !== Role.ADMIN) {
        await this.ensureAnotherActiveAdmin(tx);
      }

      const updatedUser = await tx.user.update({
        where: { id },
        data: { role },
        select: { id: true, name: true, email: true, role: true },
      });
      await tx.auditLog.create({
        data: {
          adminId,
          action: 'UPDATE_USER_ROLE',
          resourceType: 'USER',
          resourceId: id,
          metadata: { targetUser: user.email, previousRole: user.role, newRole: role },
        },
      });
      return updatedUser;
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  }

  async deleteUser(id: string, adminId: string) {
    return this.prisma.$transaction(async (tx) => {
      const user = await tx.user.findUnique({ where: { id } });
      if (!user) throw new NotFoundException(`User with ID '${id}' not found`);
      if (user.id === adminId) {
        throw new BadRequestException('Admins cannot delete their own account');
      }
      if (user.isActive && user.role === Role.ADMIN) {
        await this.ensureAnotherActiveAdmin(tx);
      }

      await tx.auditLog.create({
        data: {
          adminId,
          action: 'DELETE_USER',
          resourceType: 'USER',
          resourceId: id,
          metadata: { deletedUserEmail: user.email, deletedUserName: user.name, role: user.role },
        },
      });
      await tx.deviceToken.deleteMany({ where: { userId: id } });
      await tx.notification.deleteMany({ where: { userId: id } });
      await tx.refreshSession.deleteMany({ where: { userId: id } });
      await tx.playerProfile.deleteMany({ where: { userId: id } });
      await tx.organizerProfile.deleteMany({ where: { userId: id } });
      await tx.coachProfile.deleteMany({ where: { userId: id } });
      await tx.user.delete({ where: { id } });
      return { message: `User '${user.name}' (${user.email}) has been permanently deleted.` };
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  }

  private async ensureAnotherActiveAdmin(tx: Prisma.TransactionClient) {
    const activeAdmins = await tx.user.count({ where: { role: Role.ADMIN, isActive: true } });
    if (activeAdmins <= 1) {
      throw new BadRequestException('At least one active administrator account must remain');
    }
  }
}
