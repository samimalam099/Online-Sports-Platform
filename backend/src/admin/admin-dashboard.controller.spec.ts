import { Test, TestingModule } from '@nestjs/testing';
import { AdminDashboardController } from './admin-dashboard.controller';
import { AdminDashboardService } from './admin-dashboard.service';

describe('AdminDashboardController', () => {
  let controller: AdminDashboardController;
  let service: AdminDashboardService;

  const mockService = {
    getDashboardStats: jest.fn().mockResolvedValue({
      overview: { totalUsers: 1, totalSports: 9 },
      recentUsers: [],
    }),
    getDashboardAnalytics: jest.fn().mockResolvedValue({
      roleDistribution: [],
      userRegistrationTrend: [],
    }),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [AdminDashboardController],
      providers: [
        {
          provide: AdminDashboardService,
          useValue: mockService,
        },
      ],
    }).compile();

    controller = module.get<AdminDashboardController>(AdminDashboardController);
    service = module.get<AdminDashboardService>(AdminDashboardService);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  it('should return dashboard stats', async () => {
    const stats = await controller.getStats();
    expect(stats).toHaveProperty('overview');
    expect(service.getDashboardStats).toHaveBeenCalled();
  });

  it('should return dashboard analytics', async () => {
    const analytics = await controller.getAnalytics();
    expect(analytics).toHaveProperty('roleDistribution');
    expect(service.getDashboardAnalytics).toHaveBeenCalled();
  });
});
