import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// Metadata for a detected UPI application or bank provider
class UpiAppInfo {
  final String name;
  final String packageName;
  final String bankOrProvider;
  final Color brandColor;
  final IconData icon;
  final String shortTag;

  const UpiAppInfo({
    required this.name,
    required this.packageName,
    required this.bankOrProvider,
    required this.brandColor,
    required this.icon,
    required this.shortTag,
  });
}

class UpiUtils {
  static const String defaultMerchantVpa = 'playxera@razorpay';
  static const String defaultMerchantName = 'PlayXera Sports';

  static String? _customMerchantVpa;

  /// Returns current active merchant VPA (configured in app, .env, or default)
  static String get merchantVpa {
    if (_customMerchantVpa != null && _customMerchantVpa!.isNotEmpty) {
      return _customMerchantVpa!;
    }
    try {
      final envVpa = dotenv.env['MERCHANT_UPI_ID'];
      if (envVpa != null && envVpa.trim().isNotEmpty) {
        return envVpa.trim();
      }
    } catch (_) {}
    return defaultMerchantVpa;
  }

  /// Sets custom merchant UPI ID dynamically
  static Future<void> setMerchantVpa(String vpa) async {
    _customMerchantVpa = vpa.trim();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('merchant_upi_id', vpa.trim());
    } catch (_) {}
  }

  /// Loads persisted merchant UPI ID on app start
  static Future<void> loadPersistedMerchantVpa() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('merchant_upi_id');
      if (saved != null && saved.trim().isNotEmpty) {
        _customMerchantVpa = saved.trim();
      }
    } catch (_) {}
  }

  /// Predefined known UPI apps for quick 1-tap launching
  static const List<UpiAppInfo> popularUpiApps = [
    UpiAppInfo(
      name: 'Google Pay',
      packageName: 'com.google.android.apps.nbu.paisa.user',
      bankOrProvider: 'Google / NPCI',
      brandColor: Color(0xFF1A73E8),
      icon: Icons.account_balance_wallet_rounded,
      shortTag: 'GPAY',
    ),
    UpiAppInfo(
      name: 'PhonePe',
      packageName: 'com.phonepe.app',
      bankOrProvider: 'PhonePe / Yes Bank',
      brandColor: Color(0xFF5F259F),
      icon: Icons.phone_android_rounded,
      shortTag: 'PHONEPE',
    ),
    UpiAppInfo(
      name: 'Paytm',
      packageName: 'net.one97.paytm',
      bankOrProvider: 'Paytm Payments Bank',
      brandColor: Color(0xFF00B9F1),
      icon: Icons.payment_rounded,
      shortTag: 'PAYTM',
    ),
    UpiAppInfo(
      name: 'BHIM UPI',
      packageName: 'in.org.npci.upiapp',
      bankOrProvider: 'NPCI National Portal',
      brandColor: Color(0xFF00796B),
      icon: Icons.security_rounded,
      shortTag: 'BHIM',
    ),
    UpiAppInfo(
      name: 'Amazon Pay',
      packageName: 'in.amazon.mShop.android.shopping',
      bankOrProvider: 'Amazon Pay / Axis Bank',
      brandColor: Color(0xFFFF9900),
      icon: Icons.shopping_bag_rounded,
      shortTag: 'AMAZON',
    ),
    UpiAppInfo(
      name: 'CRED',
      packageName: 'com.dreamplug.androidapp',
      bankOrProvider: 'CRED / NPCI',
      brandColor: Color(0xFF1E1E1E),
      icon: Icons.credit_score_rounded,
      shortTag: 'CRED',
    ),
  ];

  /// Detects the target UPI application and bank partner from the user's UPI ID / VPA
  static UpiAppInfo? detectUpiApp(String upiId) {
    final clean = upiId.trim().toLowerCase();
    if (!clean.contains('@')) return null;

    final handle = '@${clean.split('@').last}';

    // 1. PhonePe handles (@ybl, @ibl, @axl)
    if (handle == '@ybl' || handle == '@ibl' || handle == '@axl') {
      final bank = handle == '@ybl'
          ? 'Yes Bank'
          : (handle == '@ibl' ? 'ICICI Bank' : 'Axis Bank');
      return UpiAppInfo(
        name: 'PhonePe',
        packageName: 'com.phonepe.app',
        bankOrProvider: 'PhonePe ($bank Partner)',
        brandColor: const Color(0xFF5F259F),
        icon: Icons.phone_android_rounded,
        shortTag: 'PHONEPE',
      );
    }

    // 2. Google Pay handles (@okhdfcbank, @okaxis, @oksbi, @okicici)
    if (handle.startsWith('@ok')) {
      final bank = handle.contains('hdfc')
          ? 'HDFC Bank'
          : handle.contains('axis')
              ? 'Axis Bank'
              : handle.contains('sbi')
                  ? 'State Bank of India'
                  : handle.contains('icici')
                      ? 'ICICI Bank'
                      : 'Partner Bank';
      return UpiAppInfo(
        name: 'Google Pay',
        packageName: 'com.google.android.apps.nbu.paisa.user',
        bankOrProvider: 'Google Pay ($bank)',
        brandColor: const Color(0xFF1A73E8),
        icon: Icons.account_balance_wallet_rounded,
        shortTag: 'GPAY',
      );
    }

    // 3. Paytm handles (@paytm, @ptaxis, @pthdfc, @ptsbi, @pticici)
    if (handle == '@paytm' || handle.startsWith('@pt')) {
      return const UpiAppInfo(
        name: 'Paytm',
        packageName: 'net.one97.paytm',
        bankOrProvider: 'Paytm Payments Bank',
        brandColor: Color(0xFF00B9F1),
        icon: Icons.payment_rounded,
        shortTag: 'PAYTM',
      );
    }

    // 4. BHIM UPI handle (@upi)
    if (handle == '@upi') {
      return const UpiAppInfo(
        name: 'BHIM UPI',
        packageName: 'in.org.npci.upiapp',
        bankOrProvider: 'NPCI BHIM',
        brandColor: Color(0xFF00796B),
        icon: Icons.security_rounded,
        shortTag: 'BHIM',
      );
    }

    // 5. Amazon Pay handles (@apl, @abfspay)
    if (handle == '@apl' || handle == '@abfspay') {
      return const UpiAppInfo(
        name: 'Amazon Pay',
        packageName: 'in.amazon.mShop.android.shopping',
        bankOrProvider: 'Amazon Pay UPI',
        brandColor: Color(0xFFFF9900),
        icon: Icons.shopping_bag_rounded,
        shortTag: 'AMAZON',
      );
    }

    // 6. CRED handle (@cred)
    if (handle == '@cred') {
      return const UpiAppInfo(
        name: 'CRED',
        packageName: 'com.dreamplug.androidapp',
        bankOrProvider: 'CRED UPI (Axis Bank)',
        brandColor: Color(0xFF1E1E1E),
        icon: Icons.credit_score_rounded,
        shortTag: 'CRED',
      );
    }

    // 7. Direct Bank Handles
    final bankMap = {
      '@sbi': ('State Bank of India', const Color(0xFF1F4E79)),
      '@icici': ('ICICI Bank (iMobile)', const Color(0xFFC0392B)),
      '@hdfcbank': ('HDFC Bank Mobile', const Color(0xFF004C8F)),
      '@axisbank': ('Axis Bank Mobile', const Color(0xFF800020)),
      '@barodampay': ('Bank of Baroda (bob World)', const Color(0xFFF37021)),
      '@pnb': ('Punjab National Bank (PNB ONE)', const Color(0xFFA5182A)),
      '@kotak': ('Kotak Mahindra Bank', const Color(0xFFED1C24)),
      '@indus': ('IndusInd Bank', const Color(0xFF7A1D2E)),
      '@federal': ('Federal Bank (FedMobile)', const Color(0xFF003F87)),
      '@rbl': ('RBL Bank (MoBank)', const Color(0xFF002D62)),
      '@idfcbank': ('IDFC FIRST Bank', const Color(0xFF9E1B32)),
      '@yesbank': ('YES Bank', const Color(0xFF004165)),
    };

    if (bankMap.containsKey(handle)) {
      final pair = bankMap[handle]!;
      return UpiAppInfo(
        name: pair.$1,
        packageName: '',
        bankOrProvider: pair.$1,
        brandColor: pair.$2,
        icon: Icons.account_balance_rounded,
        shortTag: 'BANK',
      );
    }

    // Fallback for custom or unrecognized domain
    final bankName = handle.replaceFirst('@', '').toUpperCase();
    return UpiAppInfo(
      name: '$bankName UPI',
      packageName: '',
      bankOrProvider: 'Bank UPI ($handle)',
      brandColor: const Color(0xFF2E7D32),
      icon: Icons.account_balance_rounded,
      shortTag: 'UPI',
    );
  }

  /// Builds the standard NPCI UPI URI string
  static String buildUpiUriString({
    required double amount,
    String? merchantVpa,
    String merchantName = defaultMerchantName,
    String transactionNote = 'PlayXera Topup',
    String? transactionRef,
  }) {
    final vpa = (merchantVpa != null && merchantVpa.isNotEmpty) ? merchantVpa : UpiUtils.merchantVpa;
    final cleanNote = transactionNote.replaceAll('-', ' ');
    final cleanName = merchantName.replaceAll('-', ' ');
    final trParam = (transactionRef != null && transactionRef.isNotEmpty)
        ? '&tr=${transactionRef.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')}'
        : '';
    final query = 'pa=$vpa&pn=${Uri.encodeComponent(cleanName)}&am=${amount.toStringAsFixed(2)}&cu=INR&tn=${Uri.encodeComponent(cleanNote)}$trParam';
    return 'upi://pay?$query';
  }

  /// Builds a high-resolution QR code image URL for scanning & payment
  static String buildQrCodeUrl({
    required double amount,
    String? merchantVpa,
    String merchantName = defaultMerchantName,
  }) {
    final upiPayload = buildUpiUriString(
      amount: amount,
      merchantVpa: merchantVpa,
      merchantName: merchantName,
    );
    return 'https://api.qrserver.com/v1/create-qr-code/?size=300x300&margin=8&data=${Uri.encodeComponent(upiPayload)}';
  }

  /// Checks if current merchant UPI ID is a placeholder/unregistered test ID
  static bool get isPlaceholderVpa {
    final v = merchantVpa.toLowerCase();
    return v == defaultMerchantVpa || v.contains('placeholder') || v.contains('example') || v == 'test@upi';
  }

  /// Launches the target UPI application directly (e.g. PhonePe, GPay, Paytm)
  /// or falls back to standard UPI chooser
  static Future<bool> launchUpiApp({
    required double amount,
    String? packageName,
    String? merchantVpa,
    String merchantName = defaultMerchantName,
    String transactionNote = 'PlayXera Topup',
  }) async {
    try {
      final vpa = (merchantVpa != null && merchantVpa.isNotEmpty) ? merchantVpa : UpiUtils.merchantVpa;
      final cleanNote = transactionNote.replaceAll('-', ' ');
      final cleanName = merchantName.replaceAll('-', ' ');
      final query = 'pa=$vpa&pn=${Uri.encodeComponent(cleanName)}&am=${amount.toStringAsFixed(2)}&cu=INR&tn=${Uri.encodeComponent(cleanNote)}';

      // 1. App-specific launches with intents (prevents routing to Google Play Services)
      if (packageName == 'com.phonepe.app') {
        try {
          final phonepeUri = Uri.parse('phonepe://pay?$query');
          if (await canLaunchUrl(phonepeUri)) {
            return await launchUrl(phonepeUri, mode: LaunchMode.externalApplication);
          }
          final intentUri = Uri.parse('intent://pay?$query#Intent;scheme=upi;package=com.phonepe.app;end');
          if (await canLaunchUrl(intentUri)) {
            return await launchUrl(intentUri, mode: LaunchMode.externalApplication);
          }
        } catch (_) {}
        return false;
      }

      if (packageName == 'net.one97.paytm') {
        try {
          final paytmUri = Uri.parse('paytmmp://pay?$query');
          if (await canLaunchUrl(paytmUri)) {
            return await launchUrl(paytmUri, mode: LaunchMode.externalApplication);
          }
          final intentUri = Uri.parse('intent://pay?$query#Intent;scheme=upi;package=net.one97.paytm;end');
          if (await canLaunchUrl(intentUri)) {
            return await launchUrl(intentUri, mode: LaunchMode.externalApplication);
          }
        } catch (_) {}
        return false;
      }

      if (packageName == 'com.google.android.apps.nbu.paisa.user') {
        try {
          final gpayUri = Uri.parse('gpay://upi/pay?$query');
          if (await canLaunchUrl(gpayUri)) {
            return await launchUrl(gpayUri, mode: LaunchMode.externalApplication);
          }
          final intentUri = Uri.parse('intent://pay?$query#Intent;scheme=upi;package=com.google.android.apps.nbu.paisa.user;end');
          if (await canLaunchUrl(intentUri)) {
            return await launchUrl(intentUri, mode: LaunchMode.externalApplication);
          }
        } catch (_) {}
        return false;
      }

      // 2. Generic UPI app launcher (Only when no specific package requested)
      final upiUri = Uri.parse('upi://pay?$query');
      if (await canLaunchUrl(upiUri)) {
        return await launchUrl(upiUri, mode: LaunchMode.externalApplication);
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
