import { Test, TestingModule } from '@nestjs/testing';
import { UsersService } from '../src/users/users.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { BadRequestException, NotFoundException } from '@nestjs/common';
import * as bcrypt from 'bcryptjs';

describe('UsersService', () => {
  let service: UsersService;
  let prismaService: any;

  const mockPrismaService = {
    user: {
      findUnique: jest.fn(),
      update: jest.fn(),
    },
    refreshSession: {
      updateMany: jest.fn(),
    },
    $transaction: jest.fn((cb) => cb(mockPrismaService)),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        UsersService,
        { provide: PrismaService, useValue: mockPrismaService },
      ],
    }).compile();

    service = module.get<UsersService>(UsersService);
    prismaService = module.get<PrismaService>(PrismaService);
    jest.clearAllMocks();
  });

  describe('changePassword', () => {
    it('should reject incorrect current password', async () => {
      const hashed = await bcrypt.hash('CorrectPassword123', 10);
      mockPrismaService.user.findUnique.mockResolvedValue({
        id: 'user-1',
        passwordHash: hashed,
      });

      await expect(
        service.changePassword('user-1', {
          currentPassword: 'WrongPassword123',
          newPassword: 'NewPassword123',
        }),
      ).rejects.toThrow(BadRequestException);
    });

    it('should change password successfully when current password matches', async () => {
      const hashed = await bcrypt.hash('CorrectPassword123', 10);
      mockPrismaService.user.findUnique.mockResolvedValue({
        id: 'user-1',
        passwordHash: hashed,
      });
      mockPrismaService.user.update.mockResolvedValue({ id: 'user-1' });

      const result = await service.changePassword('user-1', {
        currentPassword: 'CorrectPassword123',
        newPassword: 'NewPassword123',
      });

      expect(result.message).toContain('Password changed successfully');
      expect(mockPrismaService.refreshSession.updateMany).toHaveBeenCalled();
    });
  });
});
