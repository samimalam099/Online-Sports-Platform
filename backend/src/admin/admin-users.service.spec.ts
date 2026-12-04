import { BadRequestException } from '@nestjs/common';
import { Role } from '@prisma/client';
import { AdminUsersService } from './admin-users.service';
import { PrismaService } from '../prisma/prisma.service';

describe('AdminUsersService administrator safeguards', () => {
  const activeAdmin = {
    id: 'admin-id',
    name: 'Admin',
    email: 'admin@example.com',
    role: Role.ADMIN,
    isActive: true,
  };

  it('prevents deactivating the last active administrator', async () => {
    const tx = {
      user: {
        findUnique: jest.fn().mockResolvedValue(activeAdmin),
        count: jest.fn().mockResolvedValue(1),
        update: jest.fn(),
      },
      auditLog: { create: jest.fn() },
    };
    const prisma = {
      $transaction: jest.fn(
        (callback: (transaction: typeof tx) => Promise<unknown>) => callback(tx),
      ),
    };
    const service = new AdminUsersService(prisma as unknown as PrismaService);

    await expect(service.updateUserStatus('admin-id', false, 'another-admin'))
      .rejects.toBeInstanceOf(BadRequestException);
    expect(tx.user.update).not.toHaveBeenCalled();
  });
});
