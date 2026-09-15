import { Controller, Get, Patch, Delete, Param, Query, Body, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { Roles } from '../common/decorators/roles.decorator';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { Role } from '@prisma/client';
import { AdminUsersService } from './admin-users.service';

@Controller('admin/users')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.ADMIN)
export class AdminUsersController {
  constructor(private readonly adminUsersService: AdminUsersService) {}

  @Get('stats')
  async getUserStats() {
    return this.adminUsersService.getUserStats();
  }

  @Get()
  async getAllUsers(
    @Query('search') search?: string,
    @Query('role') role?: Role,
    @Query('isActive') isActiveStr?: string,
    @Query('state') state?: string,
    @Query('district') district?: string,
    @Query('sortBy') sortBy?: 'newest' | 'oldest' | 'name-asc' | 'name-desc' | 'role',
    @Query('page') pageStr?: string,
    @Query('limit') limitStr?: string,
  ) {
    const page = pageStr ? parseInt(pageStr, 10) : 1;
    const limit = limitStr ? parseInt(limitStr, 10) : 20;
    const isActive = isActiveStr !== undefined && isActiveStr !== '' ? isActiveStr === 'true' : undefined;

    return this.adminUsersService.findAllUsers({
      search,
      role,
      isActive,
      state,
      district,
      sortBy,
      page,
      limit,
    });
  }

  @Get(':id')
  async getUserDetail(@Param('id') id: string) {
    return this.adminUsersService.findUserDetail(id);
  }

  @Patch(':id/status')
  async updateUserStatus(
    @Param('id') id: string,
    @Body('isActive') isActive: boolean,
    @CurrentUser('id') adminId: string,
  ) {
    return this.adminUsersService.updateUserStatus(id, isActive, adminId);
  }

  @Patch(':id/role')
  async updateUserRole(
    @Param('id') id: string,
    @Body('role') role: Role,
    @CurrentUser('id') adminId: string,
  ) {
    return this.adminUsersService.updateUserRole(id, role, adminId);
  }

  @Delete(':id')
  async deleteUser(
    @Param('id') id: string,
    @CurrentUser('id') adminId: string,
  ) {
    return this.adminUsersService.deleteUser(id, adminId);
  }
}
