import { Controller, Get, Put, Post, Body, Param, UseGuards } from '@nestjs/common';
import { NotificationsService } from './notifications.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@Controller('notifications')
@UseGuards(JwtAuthGuard)
export class NotificationsController {
  constructor(private readonly notificationsService: NotificationsService) {}

  @Get()
  async getNotifications(@CurrentUser('id') userId: string) {
    const notifications = await this.notificationsService.getUserNotifications(userId);
    return {
      data: notifications,
    };
  }

  @Put(':id/read')
  async markAsRead(@Param('id') id: string, @CurrentUser('id') userId: string) {
    const updated = await this.notificationsService.markAsRead(id, userId);
    return {
      message: 'Notification marked as read',
      data: updated,
    };
  }
}
