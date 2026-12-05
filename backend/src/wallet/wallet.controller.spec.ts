import { UnauthorizedException } from '@nestjs/common';
import { WalletService } from './wallet.service';
import { WalletController } from './wallet.controller';

describe('WalletController user scoping', () => {
  it('requires an authenticated user instead of accepting a query user ID', async () => {
    const walletService = {
      getWallet: jest.fn().mockResolvedValue({ balance: 0 }),
    };
    const controller = new WalletController(
      walletService as unknown as WalletService,
    );

    await expect(controller.getWallet(undefined)).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
    expect(walletService.getWallet).not.toHaveBeenCalled();

    await Reflect.apply(controller.getWallet, controller, [
      'authenticated-user',
      'attacker-selected-user',
    ]);
    expect(walletService.getWallet).toHaveBeenCalledWith('authenticated-user');
  });
});
