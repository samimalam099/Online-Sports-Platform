import 'dart:async';
import 'dart:math';

import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../providers/payment_providers.dart';

class RazorpayWalletTopUp {
  static String newIdempotencyKey() {
    final random = Random.secure();
    return List<int>.generate(16, (_) => random.nextInt(256))
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  static Future<Map<String, dynamic>> pay({
    required double amount,
    required WalletActions actions,
    required String idempotencyKey,
  }) async {
    final order = await actions.initiateTopup(
      amount: amount,
      paymentMethod: 'RAZORPAY',
      idempotencyKey: idempotencyKey,
    );
    final keyId = order['keyId']?.toString();
    final orderId = order['orderId']?.toString();
    final amountPaise = (order['amountPaise'] as num?)?.toInt();

    if (keyId == null || !keyId.startsWith('rzp_')) {
      throw StateError('The server returned an invalid Razorpay key.');
    }
    if (orderId == null || !orderId.startsWith('order_')) {
      throw StateError('The server returned an invalid Razorpay order.');
    }
    final expectedAmountPaise = (amount * 100).round();
    if (amountPaise == null ||
        amountPaise <= 0 ||
        amountPaise != expectedAmountPaise) {
      throw StateError('The server returned an invalid Razorpay amount.');
    }

    final razorpay = Razorpay();
    try {
      final response = await _openCheckout(
        razorpay,
        keyId: keyId,
        orderId: orderId,
        amountPaise: amountPaise,
      );
      final paymentId = response.paymentId;
      final signature = response.signature;
      if (paymentId == null || signature == null) {
        throw StateError(
            'Razorpay did not return payment verification details.');
      }
      if (response.orderId != null && response.orderId != orderId) {
        throw StateError('Razorpay returned a different order than requested.');
      }
      return await actions.verifyTopup(
        orderId: orderId,
        paymentId: paymentId,
        signature: signature,
      );
    } finally {
      razorpay.clear();
    }
  }

  static Future<Map<String, String>> openGatewayOrderCheckout({
    required String keyId,
    required String orderId,
    required int amountPaise,
  }) async {
    if (!keyId.startsWith('rzp_')) {
      throw StateError('The server returned an invalid Razorpay key.');
    }
    if (!orderId.startsWith('order_') || amountPaise <= 0) {
      throw StateError('The server returned an invalid Razorpay order.');
    }
    final razorpay = Razorpay();
    try {
      final response = await _openCheckout(
        razorpay,
        keyId: keyId,
        orderId: orderId,
        amountPaise: amountPaise,
      );
      final paymentId = response.paymentId;
      final signature = response.signature;
      if (paymentId == null || signature == null) {
        throw StateError(
            'Razorpay did not return payment verification details.');
      }
      if (response.orderId != null && response.orderId != orderId) {
        throw StateError('Razorpay returned a different order than requested.');
      }
      return {
        'orderId': orderId,
        'paymentId': paymentId,
        'signature': signature,
      };
    } finally {
      razorpay.clear();
    }
  }

  static Future<PaymentSuccessResponse> _openCheckout(
    Razorpay razorpay, {
    required String keyId,
    required String orderId,
    required int amountPaise,
  }) {
    final completer = Completer<PaymentSuccessResponse>();
    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (dynamic response) {
      if (!completer.isCompleted && response is PaymentSuccessResponse) {
        completer.complete(response);
      }
    });
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (dynamic response) {
      if (!completer.isCompleted && response is PaymentFailureResponse) {
        final detail = response.message?.trim();
        final testModeHint = keyId.startsWith('rzp_test_')
            ? ' If testing UPI, use the test VPA success@razorpay.'
            : '';
        completer.completeError(
          StateError(
            'Razorpay checkout failed (code ${response.code})'
            '${detail == null || detail.isEmpty ? '' : ': $detail'}'
            '$testModeHint',
          ),
        );
      }
    });
    razorpay.open({
      'key': keyId,
      'order_id': orderId,
      'amount': amountPaise,
      'currency': 'INR',
      'name': 'Playxera',
      'description': 'Wallet top-up',
      'timeout': 900,
    });
    return completer.future;
  }
}
