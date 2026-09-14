import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { Role, Prisma } from '@prisma/client';

@Injectable()
export class AdminUsersService {
  constructor(private readonly prisma: PrismaService) {}

  async findAllUsers(search?: string, role?: Role, isActive?: boolean, page = 1, limit = 20) {
    const skip = (page - 1) * limit;

    const where: Prisma.UserWhereInput = {};
    if (role) where.role = role;
    if (isActive !== undefined) where.isActive = isActive;
    if (search) {
      where.OR = [
        { name: { contains: search } },
        { email: { contains: search } },
        { mobile: { contains: search } },
      ];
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
          playerProfile: true,
          organizerProfile: true,
          coachProfile: true,
        },
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.user.count({ where }),
    ]);

    return {
      data: users,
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
        playerProfile: true,
        organizerProfile: true,
        coachProfile: true,
      },
    });

    if (!user) {
      throw new NotFoundException(`User with ID '${id}' not found`);
    }

    return user;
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
