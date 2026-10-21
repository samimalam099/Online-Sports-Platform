import {
  Injectable,
  NotFoundException,
  BadRequestException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { UpdateUserDto } from './dto/update-user.dto';
import { UpdateOnboardingDto } from './dto/update-onboarding.dto';
import { ChangePasswordDto } from './dto/change-password.dto';
import { Role } from '@prisma/client';
import * as bcrypt from 'bcryptjs';

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  private sanitizeUser(user: any) {
    const { passwordHash, ...sanitized } = user;
    return sanitized;
  }

  async getProfile(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      include: {
        playerProfile: true,
        organizerProfile: true,
        coachProfile: true,
      },
    });

    if (!user) {
      throw new NotFoundException('User profile not found');
    }

    return this.sanitizeUser(user);
  }

  async updateProfile(userId: string, dto: UpdateUserDto) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      include: {
        playerProfile: true,
        organizerProfile: true,
        coachProfile: true,
      },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    // Check unique email if updating
    if (dto.email && dto.email !== user.email) {
      const existingEmail = await this.prisma.user.findUnique({
        where: { email: dto.email },
      });
      if (existingEmail) {
        throw new BadRequestException('User with this email already exists');
      }
    }

    // Check unique mobile if updating
    if (dto.mobile && dto.mobile !== user.mobile) {
      const existingMobile = await this.prisma.user.findUnique({
        where: { mobile: dto.mobile },
      });
      if (existingMobile) {
        throw new BadRequestException('User with this mobile number already exists');
      }
    }

    const updatedUser = await this.prisma.$transaction(async (tx) => {
      // 1. Update user fields
      await tx.user.update({
        where: { id: userId },
        data: {
          name: dto.name ?? user.name,
          email: dto.email ?? user.email,
          mobile: dto.mobile ?? user.mobile,
          ...(dto.onboardingCompleted !== undefined && { onboardingCompleted: dto.onboardingCompleted }),
          ...(dto.preferredSports !== undefined && { preferredSports: dto.preferredSports }),
        },
      });

      // 2. Update role-specific profile fields
      if (user.role === Role.PLAYER && user.playerProfile) {
        await tx.playerProfile.update({
          where: { userId },
          data: {
            bio: dto.bio ?? user.playerProfile.bio,
            city: dto.city ?? user.playerProfile.city,
            state: dto.state ?? user.playerProfile.state,
            country: dto.country ?? user.playerProfile.country,
            preferredSport: dto.preferredSport ?? user.playerProfile.preferredSport,
            primaryPosition: dto.primaryPosition ?? user.playerProfile.primaryPosition,
            experience: dto.experience ?? user.playerProfile.experience,
          },
        });
      } else if (user.role === Role.ORGANIZER) {
        await tx.organizerProfile.upsert({
          where: { userId },
          create: {
            userId,
            organizationName: dto.organizationName ?? user.name ?? 'Organization',
            description: dto.bio ?? null,
            city: dto.city ?? null,
            state: dto.state ?? null,
            country: dto.country ?? 'India',
          },
          update: {
            organizationName: dto.organizationName ?? (user.organizerProfile?.organizationName || user.name),
            description: dto.bio ?? user.organizerProfile?.description,
            city: dto.city ?? user.organizerProfile?.city,
            state: dto.state ?? user.organizerProfile?.state,
            country: dto.country ?? user.organizerProfile?.country,
          },
        });
      } else if (user.role === Role.COACH && user.coachProfile) {
        await tx.coachProfile.update({
          where: { userId },
          data: {
            specialization: dto.specialization ?? user.coachProfile.specialization,
            qualification: dto.qualification ?? user.coachProfile.qualification,
            bio: dto.bio ?? user.coachProfile.bio,
            city: dto.city ?? user.coachProfile.city,
            state: dto.state ?? user.coachProfile.state,
            country: dto.country ?? user.coachProfile.country,
          },
        });
      }

      return tx.user.findUnique({
        where: { id: userId },
        include: {
          playerProfile: true,
          organizerProfile: true,
          coachProfile: true,
        },
      });
    });

    return this.sanitizeUser(updatedUser);
  }

  async changePassword(userId: string, dto: ChangePasswordDto) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    const isCurrentPasswordValid = await bcrypt.compare(dto.currentPassword, user.passwordHash);
    if (!isCurrentPasswordValid) {
      throw new BadRequestException('Current password is incorrect');
    }

    const salt = await bcrypt.genSalt(10);
    const newPasswordHash = await bcrypt.hash(dto.newPassword, salt);

    await this.prisma.user.update({
      where: { id: userId },
      data: { passwordHash: newPasswordHash },
    });

    // Invalidate all existing refresh sessions for security
    await this.prisma.refreshSession.updateMany({
      where: { userId, revokedAt: null },
      data: { revokedAt: new Date() },
    });

    return { message: 'Password changed successfully. Please log in again.' };
  }

  async getOnboardingStatus(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: {
        id: true,
        onboardingCompleted: true,
        preferredSports: true,
        playerProfile: {
          select: { preferredSport: true },
        },
      },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    const preferredSportsList = Array.isArray(user.preferredSports)
      ? (user.preferredSports as string[])
      : user.playerProfile?.preferredSport
        ? [user.playerProfile.preferredSport]
        : [];

    return {
      userId: user.id,
      onboardingCompleted: user.onboardingCompleted,
      preferredSports: preferredSportsList,
    };
  }

  async updateOnboardingStatus(userId: string, dto: UpdateOnboardingDto) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    const updateData: any = {};
    if (dto.onboardingCompleted !== undefined) {
      updateData.onboardingCompleted = dto.onboardingCompleted;
    }
    if (dto.preferredSports !== undefined) {
      updateData.preferredSports = dto.preferredSports;
    }

    const updatedUser = await this.prisma.$transaction(async (tx) => {
      const u = await tx.user.update({
        where: { id: userId },
        data: updateData,
        select: {
          id: true,
          onboardingCompleted: true,
          preferredSports: true,
        },
      });

      if (dto.preferredSports && dto.preferredSports.length > 0) {
        await tx.playerProfile.updateMany({
          where: { userId },
          data: { preferredSport: dto.preferredSports[0] },
        });
      }

      return u;
    });

    const preferredSportsList = Array.isArray(updatedUser.preferredSports)
      ? (updatedUser.preferredSports as string[])
      : [];

    return {
      userId: updatedUser.id,
      onboardingCompleted: updatedUser.onboardingCompleted,
      preferredSports: preferredSportsList,
    };
  }

  private static userFollowsStore = new Map<string, Array<{ entityType: string; entityId: string; createdAt: string }>>();

  async getFollows(userId: string) {
    return UsersService.userFollowsStore.get(userId) || [];
  }

  async addFollow(userId: string, entityType: string, entityId: string) {
    const list = UsersService.userFollowsStore.get(userId) || [];
    if (!list.some((f) => f.entityType === entityType && f.entityId === entityId)) {
      list.push({ entityType, entityId, createdAt: new Date().toISOString() });
      UsersService.userFollowsStore.set(userId, list);
    }
    return list;
  }

  async removeFollow(userId: string, entityType: string, entityId: string) {
    const list = UsersService.userFollowsStore.get(userId) || [];
    const filtered = list.filter((f) => !(f.entityType === entityType && f.entityId === entityId));
    UsersService.userFollowsStore.set(userId, filtered);
    return filtered;
  }
}
