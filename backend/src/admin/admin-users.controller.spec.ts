import { Test, TestingModule } from '@nestjs/testing';
import { AdminUsersController } from './admin-users.controller';
import { AdminUsersService } from './admin-users.service';

describe('AdminUsersController', () => {
  let controller: AdminUsersController;

  const mockService = {
    findAllUsers: jest.fn().mockResolvedValue({
      data: [{ id: '1', email: 'admin@playxera.com', role: 'ADMIN' }],
      meta: { page: 1, limit: 20, total: 1, totalPages: 1 },
    }),
    getUserById: jest.fn().mockResolvedValue({
      id: '1',
      email: 'admin@playxera.com',
      role: 'ADMIN',
    }),
    updateUserStatus: jest.fn().mockResolvedValue({ id: '1', isActive: false }),
    updateUserRole: jest.fn().mockResolvedValue({ id: '1', role: 'COACH' }),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [AdminUsersController],
      providers: [
        {
          provide: AdminUsersService,
          useValue: mockService,
        },
      ],
    }).compile();

    controller = module.get<AdminUsersController>(AdminUsersController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  it('should return paginated users list', async () => {
    const result = await controller.getAllUsers();
    expect(result.data).toHaveLength(1);
    expect(mockService.findAllUsers).toHaveBeenCalled();
  });
});
