import { UsersController } from '../src/users/users.controller';
import { UsersService } from '../src/users/users.service';

describe('UsersController profile APIs', () => {
  let controller: UsersController;
  let usersService: {
    getProfile: jest.Mock;
    updateProfile: jest.Mock;
  };

  beforeEach(() => {
    usersService = {
      getProfile: jest.fn(),
      updateProfile: jest.fn(),
    };

    controller = new UsersController(usersService as unknown as UsersService);
  });

  describe('GET /users/me', () => {
    it('should fetch profile using the authenticated user ID', async () => {
      const profile = {
        id: 'user-1',
        name: 'Test Player',
        role: 'PLAYER',
      };

      usersService.getProfile.mockResolvedValue(profile);

      await expect(controller.getProfile('user-1')).resolves.toEqual({
        data: profile,
      });

      expect(usersService.getProfile).toHaveBeenCalledWith('user-1');
      expect(usersService.getProfile).toHaveBeenCalledTimes(1);
    });
  });

  describe('PATCH /users/me', () => {
    it('should update profile using the authenticated user ID', async () => {
      const dto = { name: 'Updated Player' };
      const updatedProfile = {
        id: 'user-1',
        name: 'Updated Player',
        role: 'PLAYER',
      };

      usersService.updateProfile.mockResolvedValue(updatedProfile);

      await expect(
        controller.updateProfile('user-1', dto as any),
      ).resolves.toEqual({
        message: 'Profile updated successfully',
        data: updatedProfile,
      });

      expect(usersService.updateProfile).toHaveBeenCalledWith('user-1', dto);
      expect(usersService.updateProfile).toHaveBeenCalledTimes(1);
    });
  });
});
