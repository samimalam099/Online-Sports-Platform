import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/features/payments/data/datasources/payment_local_data_source.dart';

void main() {
  group('Wallet Ledger & Refunds Tests', () {
    late PaymentLocalDataSource dataSource;

    setUp(() {
      dataSource = PaymentLocalDataSource();
    });

    test('getWallet returns server-authoritative wallet balance', () async {
      final wallet = await dataSource.getWallet('usr_101');

      expect(wallet.userId, equals('usr_101'));
      expect(wallet.balance, equals(1500.0));
      expect(wallet.status, equals('active'));
    });

    test('getInvoices returns tax invoice with itemized 18% tax breakdown',
        () async {
      final invoices = await dataSource.getInvoices('usr_101');

      expect(invoices.isNotEmpty, isTrue);
      final inv = invoices.first;
      expect(inv.invoiceNumber, equals('INV-2026-101'));
      expect(inv.tax, equals(144.0));
      expect(inv.amount, equals(800.0));
    });
  });
}
