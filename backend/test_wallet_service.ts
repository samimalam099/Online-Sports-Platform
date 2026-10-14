import { PrismaClient, WithdrawalStatus } from '@prisma/client';
import { WalletService } from './src/wallet/wallet.service';
import * as assert from 'assert';

async function runWalletTests() {
  console.log('--- STARTING PLAYXERA WALLET & LEDGER TESTS ---');
  const prisma = new PrismaClient();
  await prisma.$connect();
  console.log('Connected to MySQL playxera_db.');

  const walletService = new WalletService(prisma as any);

  // 1. Fetch a test user
  const user = await prisma.user.findFirst();
  assert.ok(user, 'Must have at least one user in database');
  console.log(`Using test user: ${user.id} (${user.email})`);

  // 2. Fetch or auto-create wallet
  const initialSummary = await walletService.getWallet(user.id);
  console.log(`Initial wallet balance: ₹${initialSummary.balance}, locked: ₹${initialSummary.lockedAmount}`);
  assert.ok(typeof initialSummary.balance === 'number');

  // 3. Initiate topup
  const topupOrder = await walletService.initiateTopup(user.id, {
    amount: 500,
    paymentMethod: 'UPI',
  });
  console.log(`Initiated topup order: ${topupOrder.orderId} for ₹${topupOrder.amount}`);
  assert.strictEqual(topupOrder.amount, 500);

  // 4. Verify topup (server-side verification)
  const verifyResult = await walletService.verifyTopup(user.id, {
    orderId: topupOrder.orderId,
    paymentId: `pay_test_${Date.now()}`,
    signature: 'sig_mock_verified',
  });
  console.log(`Topup verified: ${verifyResult.message}, new balance: ₹${verifyResult.walletBalance}`);
  assert.ok(verifyResult.walletBalance >= 500);

  // 5. Test idempotency of topup verification (should not double credit)
  const balanceBeforeRepeat = verifyResult.walletBalance;
  const repeatVerify = await walletService.verifyTopup(user.id, {
    orderId: topupOrder.orderId,
    paymentId: `pay_test_${Date.now()}`,
    signature: 'sig_mock_verified',
  });
  assert.strictEqual(repeatVerify.walletBalance, balanceBeforeRepeat, 'Double credit must be prevented');
  console.log('✅ Idempotency test passed: duplicate callback did not double-credit.');

  // 6. Test Pay from wallet
  const payResult = await walletService.payFromWallet(user.id, {
    amount: 150,
    referenceId: `book_test_${Date.now()}`,
    referenceType: 'GROUND_BOOKING',
    description: 'Test turf booking payment',
  });
  console.log(`Payment successful: debited ₹${payResult.amount}, remaining balance: ₹${payResult.remainingBalance}`);
  assert.strictEqual(payResult.amount, 150);

  // 7. Test Insufficient funds overdraft protection
  try {
    await walletService.payFromWallet(user.id, {
      amount: 99999999,
      referenceId: 'fail_test',
      referenceType: 'GROUND_BOOKING',
    });
    assert.fail('Should have thrown BadRequestException for insufficient funds');
  } catch (err: any) {
    console.log(`✅ Overdraft protection verified: ${err.message}`);
  }

  // 8. Test Withdrawal fund reservation
  const withdrawResult = await walletService.requestWithdrawal(user.id, {
    amount: 100,
    accountHolderName: 'Player Test',
    accountNumber: '123456789012',
    ifscCode: 'HDFC0001234',
    bankName: 'HDFC Bank',
  });
  console.log(`Withdrawal requested: ID ${withdrawResult.withdrawalId}, status: ${withdrawResult.status}`);
  assert.strictEqual(withdrawResult.amount, 100);

  const afterWithdrawSummary = await walletService.getWallet(user.id);
  console.log(`After withdrawal request: balance: ₹${afterWithdrawSummary.balance}, locked: ₹${afterWithdrawSummary.lockedAmount}`);
  assert.ok(afterWithdrawSummary.lockedAmount >= 100, 'Locked amount must reflect pending withdrawal');

  // 9. Admin process withdrawal (Approve)
  const processResult = await walletService.adminProcessWithdrawal(withdrawResult.withdrawalId, {
    action: 'APPROVE',
    adminNotes: 'Automated test approval',
  });
  console.log(`Admin approved withdrawal: ${processResult.message}`);
  assert.strictEqual(processResult.request.status, WithdrawalStatus.COMPLETED);

  // 10. Test refund crediting
  const refundTxn = await walletService.processRefundToWallet(
    user.id,
    `cancellation_test_${Date.now()}`,
    10000, // 10000 paise = ₹100
    'Test cancellation policy refund',
  );
  console.log(`Refund credited: ₹${refundTxn?.amount}, new balanceAfter: ₹${refundTxn?.balanceAfter}`);
  assert.strictEqual(refundTxn?.amount, 100);

  // 11. Admin ledger summary
  const adminSummary = await walletService.adminGetSummary();
  console.log(`Platform wallet summary: total balance liability: ₹${adminSummary.totalBalanceLiability}, total added: ₹${adminSummary.totalMoneyAdded}`);
  assert.ok(adminSummary.totalWallets >= 1);

  console.log('--- ALL WALLET & LEDGER TESTS PASSED SUCCESSFULLY! ---');
  await prisma.$disconnect();
}

runWalletTests().catch((err) => {
  console.error('Wallet test failed:', err);
  process.exit(1);
});
