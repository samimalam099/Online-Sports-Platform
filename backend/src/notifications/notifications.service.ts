import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateNotificationDto } from './dto/create-notification.dto';
import { GetNotificationsDto } from './dto/get-notifications.dto';
import { DeviceTokenDto } from './dto/device-token.dto';
import { Prisma } from '@prisma/client';

@Injectable()
export class NotificationsService {
  constructor(private readonly prisma: PrismaService) {}

  async getFirstUser() {
    return this.prisma.user.findFirst();
  }

  async getUserNotifications(userId: string, query?: GetNotificationsDto) {
    const page = query?.page || 1;
    const limit = query?.limit || 20;
    const skip = (page - 1) * limit;

    const where: Prisma.NotificationWhereInput = { userId };
    if (query?.isRead !== undefined) {
      where.isRead = query.isRead;
    }
    if (query?.type) {
      where.type = query.type;
    }

    const [data, total, unreadCount] = await Promise.all([
      this.prisma.notification.findMany({
        where,
        skip,
        take: limit,
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.notification.count({ where }),
      this.prisma.notification.count({ where: { userId, isRead: false } }),
    ]);

    const totalPages = Math.ceil(total / limit) || 1;

    return {
      data,
      meta: {
        total,
        page,
        limit,
        totalPages,
        unreadCount,
      },
    };
  }

  async getUnreadCount(userId: string) {
    const count = await this.prisma.notification.count({
      where: { userId, isRead: false },
    });
    return { count };
  }

  async markAsRead(id: string, userId: string) {
    const notification = await this.prisma.notification.findUnique({
      where: { id },
    });

    if (!notification || notification.userId !== userId) {
      throw new NotFoundException('Notification not found');
    }

    return this.prisma.notification.update({
      where: { id },
      data: { isRead: true },
    });
  }

  async markAllAsRead(userId: string) {
    const updated = await this.prisma.notification.updateMany({
      where: { userId, isRead: false },
      data: { isRead: true },
    });
    return { message: 'All notifications marked as read', count: updated.count };
  }

  async deleteNotification(id: string, userId: string) {
    const notification = await this.prisma.notification.findUnique({
      where: { id },
    });

    if (!notification || notification.userId !== userId) {
      throw new NotFoundException('Notification not found');
    }

    await this.prisma.notification.delete({
      where: { id },
    });

    return { message: 'Notification deleted successfully' };
  }

  async clearAllNotifications(userId: string) {
    const deleted = await this.prisma.notification.deleteMany({
      where: { userId },
    });
    return { message: 'All notifications cleared', count: deleted.count };
  }

  async createNotification(dto: CreateNotificationDto) {
    // Avoid spam duplicates created within last 5 seconds
    const fiveSecondsAgo = new Date(Date.now() - 5000);
    const existing = await this.prisma.notification.findFirst({
      where: {
        userId: dto.userId,
        title: dto.title,
        message: dto.message,
        createdAt: { gte: fiveSecondsAgo },
      },
    });

    if (existing) {
      return existing;
    }

    return this.prisma.notification.create({
      data: {
        userId: dto.userId,
        title: dto.title,
        message: dto.message,
        type: dto.type || 'GENERAL',
        metadata: dto.metadata ? (dto.metadata as any) : undefined,
      },
    });
  }

  async registerDeviceToken(userId: string, dto: DeviceTokenDto) {
    return this.prisma.deviceToken.upsert({
      where: { token: dto.token },
      create: {
        userId,
        token: dto.token,
        platform: dto.platform || 'ANDROID',
      },
      update: {
        userId,
        platform: dto.platform || 'ANDROID',
      },
    });
  }

  async unregisterDeviceToken(userId: string, token: string) {
    const deviceToken = await this.prisma.deviceToken.findUnique({
      where: { token },
    });

    if (!deviceToken || deviceToken.userId !== userId) {
      throw new NotFoundException('Device token not found');
    }

    await this.prisma.deviceToken.delete({
      where: { token },
    });

    return { message: 'Device token unregistered successfully' };
  }
}
