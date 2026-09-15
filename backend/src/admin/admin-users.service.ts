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
      let stateVal = 'Not provided';
      let districtVal = 'Not provided';
      let countryVal = 'India';

      if (u.playerProfile) {
        stateVal = u.playerProfile.state || stateVal;
        districtVal = u.playerProfile.city || districtVal;
        countryVal = u.playerProfile.country || countryVal;
      } else if (u.organizerProfile) {
        stateVal = u.organizerProfile.state || stateVal;
        districtVal = u.organizerProfile.city || districtVal;
        countryVal = u.organizerProfile.country || countryVal;
      } else if (u.coachProfile) {
        stateVal = u.coachProfile.state || stateVal;
        districtVal = u.coachProfile.city || districtVal;
        countryVal = u.coachProfile.country || countryVal;
      }

      return {
        ...u,
        state: stateVal,
        district: districtVal,
        country: countryVal,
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
          select: { id: true, name: true, city: true, state: true, status: true, createdAt: true },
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

    let stateVal = 'Not provided';
    let districtVal = 'Not provided';
    let countryVal = 'India';

    if (user.playerProfile) {
      stateVal = user.playerProfile.state || stateVal;
      districtVal = user.playerProfile.city || districtVal;
      countryVal = user.playerProfile.country || countryVal;
    } else if (user.organizerProfile) {
      stateVal = user.organizerProfile.state || stateVal;
      districtVal = user.organizerProfile.city || districtVal;
      countryVal = user.organizerProfile.country || countryVal;
    } else if (user.coachProfile) {
      stateVal = user.coachProfile.state || stateVal;
      districtVal = user.coachProfile.city || districtVal;
      countryVal = user.coachProfile.country || countryVal;
    }

    return {
      ...user,
      state: stateVal,
      district: districtVal,
      country: countryVal,
    };
  }

  async updateUserStatus(id: string, isActive: boolean, adminId: string) {
    const user = await this.prisma.user.findUnique({ where: { id } });
    if (!user) {
      throw new NotFoundException(`User with ID '${id}' not found`);
    }

    if (user.id === adminId && !isActive) {
      throw new BadRequestException('Admins cannot deactivate their own account');
    }

    const updatedUser = await this.prisma.user.update({
      where: { id },
      data: { isActive },
      select: {
        id: true,
        name: true,
        email: true,
        role: true,
        isActive: true,
      },
    });

    // Record Audit Log
    await this.prisma.auditLog.create({
      data: {
        adminId,
        action: isActive ? 'ACTIVATE_USER' : 'DEACTIVATE_USER',
        resourceType: 'USER',
        resourceId: id,
        metadata: { targetUser: user.email, previousStatus: user.isActive, newStatus: isActive },
      },
    });

    return updatedUser;
  }

  async updateUserRole(id: string, role: Role, adminId: string) {
    const user = await this.prisma.user.findUnique({ where: { id } });
    if (!user) {
      throw new NotFoundException(`User with ID '${id}' not found`);
    }

    const updatedUser = await this.prisma.user.update({
      where: { id },
      data: { role },
      select: {
        id: true,
        name: true,
        email: true,
        role: true,
      },
    });

    // Record Audit Log
    await this.prisma.auditLog.create({
      data: {
        adminId,
        action: 'UPDATE_USER_ROLE',
        resourceType: 'USER',
        resourceId: id,
        metadata: { targetUser: user.email, previousRole: user.role, newRole: role },
      },
    });

    return updatedUser;
  }

  async deleteUser(id: string, adminId: string) {
    const user = await this.prisma.user.findUnique({ where: { id } });
    if (!user) {
      throw new NotFoundException(`User with ID '${id}' not found`);
    }

    if (user.id === adminId) {
      throw new BadRequestException('Admins cannot delete their own account');
    }

    await this.prisma.$transaction(async (tx) => {
      await tx.deviceToken.deleteMany({ where: { userId: id } });
      await tx.notification.deleteMany({ where: { userId: id } });
      await tx.refreshSession.deleteMany({ where: { userId: id } });
      await tx.playerProfile.deleteMany({ where: { userId: id } });
      await tx.organizerProfile.deleteMany({ where: { userId: id } });
      await tx.coachProfile.deleteMany({ where: { userId: id } });
      await tx.user.delete({ where: { id } });
    });

    await this.prisma.auditLog.create({
      data: {
        adminId,
        action: 'DELETE_USER',
        resourceType: 'USER',
        resourceId: id,
        metadata: { deletedUserEmail: user.email, deletedUserName: user.name, role: user.role },
      },
    });

    return { message: `User '${user.name}' (${user.email}) has been permanently deleted.` };
  }
}
