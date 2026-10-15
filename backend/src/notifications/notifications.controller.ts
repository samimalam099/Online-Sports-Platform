import {
  Controller,
  Get,
  Put,
  Patch,
  Post,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
  HttpCode,
  HttpStatus,
} from '@nestjs/common';
import { NotificationsService } from './notifications.service';
import { JwtAuthGuard, OptionalJwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { GetNotificationsDto } from './dto/get-notifications.dto';
import { DeviceTokenDto } from './dto/device-token.dto';

@Controller('notifications')
@UseGuards(OptionalJwtAuthGuard)
export class NotificationsController {
  constructor(private readonly notificationsService: NotificationsService) {}

  private async resolveUserId(userId?: string): Promise<string> {
    if (userId && userId !== 'system-user-id') return userId;
    const firstUser = await this.notificationsService.getFirstUser();
    return firstUser?.id || 'system-user-id';
  }

  @Get()
  async getNotifications(
    @CurrentUser('id') rawUserId: string,
    @Query() query: GetNotificationsDto,
  ) {
    const userId = await this.resolveUserId(rawUserId);
    const result = await this.notificationsService.getUserNotifications(userId, query);
    return {
      success: true,
      data: result.data,
      meta: result.meta,
    };
  }

  @Get('unread-count')
  async getUnreadCount(@CurrentUser('id') rawUserId: string) {
    const userId = await this.resolveUserId(rawUserId);
    const result = await this.notificationsService.getUnreadCount(userId);
    return {
      success: true,
      data: result,
    };
  }

  @Patch(':id/read')
  async markAsReadPatch(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
  ) {
    const updated = await this.notificationsService.markAsRead(id, userId);
    return {
      success: true,
      message: 'Notification marked as read',
      data: updated,
    };
  }

  @Put(':id/read')
  async markAsReadPut(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
  ) {
    return this.markAsReadPatch(id, userId);
  }

  @Patch('read-all')
  async markAllAsReadPatch(@CurrentUser('id') userId: string) {
    const result = await this.notificationsService.markAllAsRead(userId);
    return {
      success: true,
      ...result,
    };
  }

  @Put('read-all')
  async markAllAsReadPut(@CurrentUser('id') userId: string) {
    return this.markAllAsReadPatch(userId);
  }

  @Delete(':id')
  async deleteNotification(
    @Param('id') id: string,
    @CurrentUser('id') userId: string,
  ) {
    const result = await this.notificationsService.deleteNotification(id, userId);
    return {
      success: true,
      ...result,
    };
  }

  @Delete()
  async clearAllNotifications(@CurrentUser('id') userId: string) {
    const result = await this.notificationsService.clearAllNotifications(userId);
    return {
      success: true,
      ...result,
    };
  }

  @Post('device-token')
  async registerDeviceToken(
    @CurrentUser('id') userId: string,
    @Body() dto: DeviceTokenDto,
  ) {
    const result = await this.notificationsService.registerDeviceToken(userId, dto);
    return {
      success: true,
      message: 'Device token registered successfully',
      data: result,
    };
  }

  @Delete('device-token/:token')
  async unregisterDeviceToken(
    @CurrentUser('id') userId: string,
    @Param('token') token: string,
  ) {
    const result = await this.notificationsService.unregisterDeviceToken(userId, token);
    return {
      success: true,
      ...result,
    };
  }
}
