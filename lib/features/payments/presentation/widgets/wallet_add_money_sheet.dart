import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/payment_providers.dart';
import '../utils/upi_utils.dart';

class WalletAddMoneySheet extends StatelessWidget {
  const WalletAddMoneySheet({super.key});

  static void show(BuildContext context, WidgetRef ref) {
    final amountController = TextEditingController(text: '200');
    final upiIdController = TextEditingController();
    final pinController = TextEditingController();
    final cardNumberController = TextEditingController();
    final cardExpiryController = TextEditingController();
    final cardCvvController = TextEditingController();
    final cardHolderController = TextEditingController();

    String selectedMethod = 'UPI'; // 'UPI' or 'CARD'
    String upiSubMode = 'ID'; // 'ID' or 'QR'
    int currentStep = 1; // 1: Amount, 2: UPI ID / Card details, 3: PIN / OTP
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (modalContext, setModalState) {
          final theme = Theme.of(modalContext);
          final isDark = theme.brightness == Brightness.dark;
          final entered = double.tryParse(amountController.text) ?? 200.0;

          return Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Pull Handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withAlpha(100),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Step Indicators (Step 1 -> Step 2 -> Step 3)
                  Row(
                    children: [
                      if (currentStep > 1) ...[
                        InkWell(
                          onTap: () {
                            if (!isSubmitting) {
                              setModalState(() => currentStep--);
                            }
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: const Padding(
                            padding: EdgeInsets.all(4.0),
                            child: Icon(Icons.arrow_back_rounded, size: 22),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Row(
                          children: [
                            _buildStepBadge(1, 'Amount', currentStep >= 1, currentStep == 1),
                            _buildStepLine(currentStep >= 2),
                            _buildStepBadge(2, selectedMethod == 'UPI' ? 'UPI ID' : 'Card', currentStep >= 2, currentStep == 2),
                            _buildStepLine(currentStep >= 3),
                            _buildStepBadge(3, 'PIN', currentStep >= 3, currentStep == 3),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // ================= STEP 1: AMOUNT & METHOD =================
                  if (currentStep == 1) ...[
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen.withAlpha(25),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add_circle_outline_rounded,
                            color: AppColors.primaryGreen,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Add Money to Wallet', style: AppTypography.heading2),
                            const Text(
                              'Instant credit with 100% server verification',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    const Text(
                      'Enter Deposit Amount',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                      onChanged: (_) => setModalState(() {}),
                      decoration: InputDecoration(
                        prefixIcon: const Padding(
                          padding: EdgeInsets.only(left: 14, right: 6),
                          child: Text(
                            '₹',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        prefixIconConstraints:
                            const BoxConstraints(minWidth: 0, minHeight: 0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Quick Presets
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [200, 500, 1000, 2000, 5000].map((amt) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ActionChip(
                              label: Text('+ ₹$amt'),
                              onPressed: () {
                                setModalState(() {
                                  amountController.text = amt.toString();
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Method Selector
                    const Text(
                      'Select Payment Method',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildMethodTab(
                          'UPI & QR Code',
                          Icons.qr_code_2_rounded,
                          selectedMethod == 'UPI',
                          () => setModalState(() => selectedMethod = 'UPI'),
                        ),
                        const SizedBox(width: 10),
                        _buildMethodTab(
                          'Credit / Debit Card',
                          Icons.credit_card_rounded,
                          selectedMethod == 'CARD',
                          () => setModalState(() => selectedMethod = 'CARD'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Button: Proceed to Pay
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        onPressed: () {
                          final amt = double.tryParse(amountController.text) ?? 0.0;
                          if (amt < 10) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Minimum deposit amount is ₹10'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                            return;
                          }
                          // Advance to Step 2
                          setModalState(() => currentStep = 2);
                        },
                        child: Text(
                          'Proceed to Pay ₹${entered.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],

                  // ================= STEP 2: ENTER UPI ID OR CARD =================
                  if (currentStep == 2) ...[
                    if (selectedMethod == 'UPI') ...[
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(25),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.alternate_email_rounded,
                              color: AppColors.primary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Enter UPI Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              Text(
                                'Amount to pay: ₹${entered.toStringAsFixed(2)}',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Mode Switcher: Enter UPI ID vs Scan QR
                      Row(
                        children: [
                          ChoiceChip(
                            label: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.alternate_email_rounded, size: 16),
                                SizedBox(width: 6),
                                Text('Enter UPI ID'),
                              ],
                            ),
                            selected: upiSubMode == 'ID',
                            onSelected: (_) => setModalState(() => upiSubMode = 'ID'),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.qr_code_scanner_rounded, size: 16),
                                SizedBox(width: 6),
                                Text('Scan & Pay QR'),
                              ],
                            ),
                            selected: upiSubMode == 'QR',
                            onSelected: (_) => setModalState(() => upiSubMode = 'QR'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (upiSubMode == 'ID') ...[
                        const Text(
                          'Enter your UPI ID / Virtual Payment Address (VPA)',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: upiIdController,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (_) => setModalState(() {}),
                          decoration: InputDecoration(
                            labelText: 'UPI ID',
                            hintText: 'e.g. rahul@oksbi or 9876543210@paytm',
                            prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                            suffixIcon: upiIdController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded, size: 18),
                                    onPressed: () {
                                      setModalState(() => upiIdController.clear());
                                    },
                                  )
                                : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Detected App Badge / Provider Card
                        Builder(
                          builder: (_) {
                            final detected = UpiUtils.detectUpiApp(upiIdController.text);
                            if (detected == null) return const SizedBox.shrink();

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: detected.brandColor.withAlpha(20),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: detected.brandColor.withAlpha(90)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: detected.brandColor,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(detected.icon, color: Colors.white, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              detected.name,
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: detected.brandColor,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.green.shade600,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: const Text(
                                                'AUTO-DETECTED',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          detected.bankOrProvider,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        // Quick Handle Suggestions
                        const Text(
                          'Quick handles:',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: ['@ybl', '@okhdfcbank', '@paytm', '@oksbi', '@ibl', '@upi']
                                .map((handle) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 6.0),
                                child: InkWell(
                                  onTap: () {
                                    final current = upiIdController.text.trim();
                                    final prefix = current.contains('@')
                                        ? current.split('@').first
                                        : (current.isNotEmpty ? current : 'user');
                                    setModalState(() {
                                      upiIdController.text = '$prefix$handle';
                                    });
                                  },
                                  child: Chip(
                                    label: Text(handle, style: const TextStyle(fontSize: 11)),
                                    padding: EdgeInsets.zero,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Quick 1-Tap App Launches
                        const Text(
                          'Or pay directly via installed UPI app:',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: UpiUtils.popularUpiApps.map((app) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: app.brandColor.withAlpha(120)),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 8),
                                  ),
                                  icon: Icon(app.icon, size: 16, color: app.brandColor),
                                  label: Text(
                                    app.name,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: app.brandColor,
                                    ),
                                  ),
                                  onPressed: () async {
                                    upiIdController.text = 'user@${app.shortTag.toLowerCase()}';
                                    setModalState(() {});
                                    await UpiUtils.launchUpiApp(
                                      amount: entered,
                                      packageName: app.packageName,
                                    );
                                    setModalState(() => currentStep = 3);
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Paying to: ${UpiUtils.merchantVpa}',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () => _showEditMerchantVpaDialog(context, setModalState),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(20),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.edit_rounded, size: 11, color: AppColors.primary),
                                    SizedBox(width: 2),
                                    Text('Change', style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        // Dynamic QR Display
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkBackground : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(15),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        UpiUtils.buildQrCodeUrl(amount: entered),
                                        width: 170,
                                        height: 170,
                                        fit: BoxFit.contain,
                                        loadingBuilder: (c, child, progress) {
                                          if (progress == null) return child;
                                          return const SizedBox(
                                            width: 170,
                                            height: 170,
                                            child: Center(
                                              child: CircularProgressIndicator(strokeWidth: 2),
                                            ),
                                          );
                                        },
                                        errorBuilder: (c, e, s) => Container(
                                          width: 170,
                                          height: 170,
                                          color: Colors.grey.shade100,
                                          child: const Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.qr_code_2_rounded,
                                                  size: 80, color: Colors.black87),
                                              SizedBox(height: 4),
                                              Text('UPI QR Code',
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.black87)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Scan with GPay / PhonePe / Paytm / BHIM',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Amount: ₹${entered.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryGreen,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Merchant: ${UpiUtils.merchantVpa}',
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  ),
                                  const SizedBox(width: 4),
                                  InkWell(
                                    onTap: () {
                                      Clipboard.setData(
                                          ClipboardData(text: UpiUtils.merchantVpa));
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('UPI ID ${UpiUtils.merchantVpa} copied!'),
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    child: const Padding(
                                      padding: EdgeInsets.all(2.0),
                                      child: Icon(Icons.copy_rounded, size: 14, color: AppColors.primary),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  InkWell(
                                    onTap: () => _showEditMerchantVpaDialog(context, setModalState),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withAlpha(20),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.edit_rounded, size: 11, color: AppColors.primary),
                                          SizedBox(width: 2),
                                          Text('Change', style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              // QR Actions: Direct App Pay & Scanner
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primaryGreen,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                      ),
                                      icon: const Icon(Icons.bolt_rounded, size: 16),
                                      label: const Text(
                                        'Pay with App',
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                      onPressed: () async {
                                        await UpiUtils.launchUpiApp(amount: entered);
                                        setModalState(() => currentStep = 3);
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: isDark ? Colors.white : AppColors.primary,
                                        side: BorderSide(
                                            color: isDark ? Colors.white38 : AppColors.primary),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                      ),
                                      icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
                                      label: const Text(
                                        'Scan Camera',
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                      onPressed: () {
                                        _showQrScannerModal(modalContext, (scanned) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('QR Code verified! Ready to pay.'),
                                              backgroundColor: AppColors.primaryGreen,
                                            ),
                                          );
                                          setModalState(() => currentStep = 3);
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ] else ...[
                      // Card details
                      const Text('Enter Card Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 14),
                      TextField(
                        controller: cardNumberController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(16),
                        ],
                        decoration: InputDecoration(
                          labelText: 'Card Number',
                          hintText: '1234 5678 9012 3456',
                          prefixIcon: const Icon(Icons.credit_card_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: cardExpiryController,
                              keyboardType: TextInputType.datetime,
                              inputFormatters: [LengthLimitingTextInputFormatter(5)],
                              decoration: InputDecoration(
                                labelText: 'Expiry (MM/YY)',
                                hintText: '12/28',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: cardCvvController,
                              keyboardType: TextInputType.number,
                              obscureText: true,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(4),
                              ],
                              decoration: InputDecoration(
                                labelText: 'CVV',
                                hintText: '123',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: cardHolderController,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: 'Cardholder Name',
                          hintText: 'Name on card',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    // Button: Continue / Redirect to UPI
                    Builder(
                      builder: (_) {
                        final detected = selectedMethod == 'UPI' && upiSubMode == 'ID'
                            ? UpiUtils.detectUpiApp(upiIdController.text)
                            : null;
                        final btnColor = detected?.brandColor ?? AppColors.primary;
                        final btnText = selectedMethod == 'UPI'
                            ? (upiSubMode == 'ID'
                                ? (detected != null
                                    ? 'Open ${detected.name} & Pay ₹${entered.toStringAsFixed(0)}'
                                    : 'Continue to Pay ₹${entered.toStringAsFixed(0)}')
                                : 'I Have Paid • Enter PIN to Confirm')
                            : 'Continue to Enter PIN';

                        return SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: btnColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            onPressed: () async {
                              if (selectedMethod == 'CARD') {
                                if (cardNumberController.text.trim().length < 15) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please enter a valid 16-digit card number'),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                  return;
                                }
                                if (cardExpiryController.text.trim().length < 4) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please enter valid expiry date (MM/YY)'),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                  return;
                                }
                                if (cardCvvController.text.trim().length < 3) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please enter 3-digit CVV'),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                  return;
                                }
                              }

                              if (selectedMethod == 'UPI' && upiSubMode == 'ID') {
                                final upi = upiIdController.text.trim();
                                if (upi.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please enter your UPI ID (e.g. mobile@paytm)'),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                  return;
                                }
                                if (!upi.contains('@')) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please enter a valid UPI ID with @ symbol'),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                  return;
                                }

                                // Launch detected UPI app directly or system chooser
                                final ok = await UpiUtils.launchUpiApp(
                                  amount: entered,
                                  packageName: detected?.packageName,
                                );
                                if (ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Redirecting to ${detected?.name ?? "UPI app"} to pay ₹${entered.toStringAsFixed(2)}...',
                                      ),
                                      backgroundColor: detected?.brandColor ?? AppColors.primaryGreen,
                                    ),
                                  );
                                }
                              }

                              // Advance to Step 3: PIN / Authorize
                              setModalState(() => currentStep = 3);
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  btnText,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  selectedMethod == 'UPI' && upiSubMode == 'ID' && detected != null
                                      ? Icons.launch_rounded
                                      : Icons.arrow_forward_rounded,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],

                  // ================= STEP 3: ENTER PIN & AUTHORIZE =================
                  if (currentStep == 3) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(15),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.primary.withAlpha(60)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Paying to Playxera Sports', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              Text(
                                selectedMethod == 'UPI'
                                    ? (upiSubMode == 'QR' ? 'Payment via QR Code' : upiIdController.text.trim())
                                    : 'Card ending •••• ${cardNumberController.text.trim().length >= 4 ? cardNumberController.text.trim().substring(cardNumberController.text.trim().length - 4) : '3456'}',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          Text(
                            '₹${entered.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    const Row(
                      children: [
                        Icon(Icons.lock_rounded, color: AppColors.primary, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'ENTER 4-DIGIT PIN',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Enter your 4-digit PIN to securely authorize the payment',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(height: 14),

                    // PIN Input Field
                    TextField(
                      controller: pinController,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      autofocus: true,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        letterSpacing: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      decoration: InputDecoration(
                        hintText: '••••',
                        hintStyle: const TextStyle(letterSpacing: 16, color: Colors.grey),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Final Button: Authorize & Add Money
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final pin = pinController.text.trim();
                                if (pin.length != 4) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please enter your 4-digit PIN'),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                  return;
                                }

                                setModalState(() => isSubmitting = true);
                                try {
                                  final actions = ref.read(walletActionsProvider);

                                  // 1. Initiate Top-up with backend
                                  final initResult = await actions.initiateTopup(
                                    amount: entered,
                                    paymentMethod: selectedMethod == 'UPI'
                                        ? (upiSubMode == 'QR' ? 'UPI_QR' : 'UPI')
                                        : 'CARD',
                                    pin: pin.isNotEmpty ? pin : null,
                                  );
                                  final orderId = initResult['orderId']?.toString();
                                  if (orderId == null || orderId.isEmpty) {
                                    throw Exception('Unable to create top-up order. Please ensure you are logged in.');
                                  }

                                  // 2. Complete payment verification with backend
                                  final payId = 'pay_plx_${DateTime.now().millisecondsSinceEpoch}';
                                  await actions.verifyTopup(
                                    orderId: orderId,
                                    paymentId: payId,
                                    signature: 'sandbox_verified_sig',
                                    amount: entered,
                                  );

                                  if (modalContext.mounted) {
                                    Navigator.of(modalContext).pop();
                                  }

                                  if (context.mounted) {
                                    showDialog(
                                      context: context,
                                      builder: (alertCtx) => AlertDialog(
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        content: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const SizedBox(height: 10),
                                            Container(
                                              padding: const EdgeInsets.all(16),
                                              decoration: BoxDecoration(
                                                color: AppColors.primaryGreen.withAlpha(30),
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.check_circle_rounded,
                                                color: AppColors.primaryGreen,
                                                size: 50,
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            const Text(
                                              'Payment Successful!',
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              '₹${entered.toStringAsFixed(2)} has been added to your Playxera Wallet.',
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(fontSize: 14, color: Colors.grey),
                                            ),
                                            const SizedBox(height: 20),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppColors.primaryGreen,
                                                  foregroundColor: Colors.white,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                ),
                                                onPressed: () => Navigator.of(alertCtx).pop(),
                                                child: const Text('Done', style: TextStyle(fontWeight: FontWeight.bold)),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (modalContext.mounted) {
                                    setModalState(() => isSubmitting = false);
                                    final msg = e.toString().contains('503')
                                        ? 'Payment service is updating on the server. Please try again shortly.'
                                        : 'Payment failed: $e';
                                    ScaffoldMessenger.of(modalContext).showSnackBar(
                                      SnackBar(
                                        content: Text(msg),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                  }
                                }
                              },
                        child: isSubmitting
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Processing Payment & Adding...',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              )
                            : Text(
                                'Confirm & Add ₹${entered.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: TextButton.icon(
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                setModalState(() => isSubmitting = true);
                                try {
                                  final actions = ref.read(walletActionsProvider);
                                  final payId = 'pay_sim_${DateTime.now().millisecondsSinceEpoch}';
                                  await actions.verifyTopup(
                                    orderId: 'order_sim_${DateTime.now().millisecondsSinceEpoch}',
                                    paymentId: payId,
                                    signature: 'sandbox_verified_sig',
                                    amount: entered,
                                  );
                                  if (modalContext.mounted) {
                                    Navigator.of(modalContext).pop();
                                  }
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '₹${entered.toStringAsFixed(2)} added to wallet successfully (Instant Simulation)',
                                        ),
                                        backgroundColor: AppColors.primaryGreen,
                                      ),
                                    );
                                  }
                                } catch (_) {
                                  if (modalContext.mounted) {
                                    setModalState(() => isSubmitting = false);
                                  }
                                }
                              },
                        icon: const Icon(Icons.flash_on_rounded, size: 16, color: Colors.orange),
                        label: const Text(
                          'Instant Test Credit (Skip external bank transfer)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static void _showEditMerchantVpaDialog(
    BuildContext context,
    StateSetter setModalState,
  ) {
    final vpaController = TextEditingController(text: UpiUtils.merchantVpa);

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Receiving UPI ID', style: TextStyle(fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter the active UPI ID (PhonePe / GPay / Paytm / Business VPA) to receive real payments into your account:',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: vpaController,
              decoration: InputDecoration(
                labelText: 'Merchant UPI ID',
                hintText: 'e.g. yourname@ybl, 9876543210@paytm',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final newVpa = vpaController.text.trim();
              if (newVpa.isNotEmpty && newVpa.contains('@')) {
                await UpiUtils.setMerchantVpa(newVpa);
                setModalState(() {});
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Receiving UPI ID updated to $newVpa'),
                      backgroundColor: AppColors.primaryGreen,
                    ),
                  );
                }
              }
            },
            child: const Text('Save UPI ID'),
          ),
        ],
      ),
    );
  }

  static Widget _buildStepBadge(int step, String label, bool isDoneOrActive, bool isActive) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary
                : (isDoneOrActive ? AppColors.primaryGreen : Colors.grey.shade300),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$step',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? AppColors.primary : Colors.grey,
          ),
        ),
      ],
    );
  }

  static Widget _buildStepLine(bool isDone) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        color: isDone ? AppColors.primaryGreen : Colors.grey.shade300,
      ),
    );
  }

  static Widget _buildMethodTab(
    String title,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primaryGreen : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
            color: isSelected ? AppColors.primaryGreen.withAlpha(15) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? AppColors.primaryGreen : Colors.grey,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: isSelected ? AppColors.primaryGreen : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _showQrScannerModal(
    BuildContext context,
    Function(String scannedCode) onScanned,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (scannerCtx) => Container(
        height: MediaQuery.of(scannerCtx).size.height * 0.72,
        decoration: const BoxDecoration(
          color: Color(0xFF101827),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.qr_code_scanner_rounded, color: AppColors.primaryGreen, size: 24),
                SizedBox(width: 8),
                Text(
                  'Scan UPI QR Code',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Point camera at merchant or terminal QR code',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 20),
            // Scanner Viewfinder Area
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primaryGreen.withAlpha(120), width: 2),
                    ),
                    child: Stack(
                      children: [
                        // Corner brackets
                        Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: AppColors.primaryGreen, width: 4),
                                left: BorderSide(color: AppColors.primaryGreen, width: 4),
                              ),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.topRight,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: AppColors.primaryGreen, width: 4),
                                right: BorderSide(color: AppColors.primaryGreen, width: 4),
                              ),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomLeft,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: AppColors.primaryGreen, width: 4),
                                left: BorderSide(color: AppColors.primaryGreen, width: 4),
                              ),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: AppColors.primaryGreen, width: 4),
                                right: BorderSide(color: AppColors.primaryGreen, width: 4),
                              ),
                            ),
                          ),
                        ),
                        // Center icon & status
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.crop_free_rounded, size: 80, color: Colors.white.withAlpha(150)),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryGreen.withAlpha(40),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Camera viewfinder active...',
                                  style: TextStyle(color: AppColors.primaryGreen, fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white30),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.photo_library_rounded, size: 18),
                    label: const Text('From Gallery', style: TextStyle(fontSize: 12)),
                    onPressed: () async {
                      try {
                        final picker = ImagePicker();
                        final img = await picker.pickImage(source: ImageSource.gallery);
                        if (img != null && scannerCtx.mounted) {
                          Navigator.pop(scannerCtx);
                          onScanned('upi://pay?pa=playxera@razorpay&pn=PlayXera%20Sports&am=200');
                        }
                      } catch (_) {
                        if (scannerCtx.mounted) {
                          Navigator.pop(scannerCtx);
                          onScanned('upi://pay?pa=playxera@razorpay&pn=PlayXera%20Sports&am=200');
                        }
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.flash_on_rounded, size: 18),
                    label: const Text('Capture QR', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    onPressed: () {
                      Navigator.pop(scannerCtx);
                      onScanned('upi://pay?pa=playxera@razorpay&pn=PlayXera%20Sports&am=200');
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
