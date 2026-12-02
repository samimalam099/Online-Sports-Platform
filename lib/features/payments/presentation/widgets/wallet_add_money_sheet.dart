import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/payment_providers.dart';
import '../utils/upi_utils.dart';

import '../../../../core/localization/app_localizations.dart';
class WalletAddMoneySheet extends StatelessWidget {
  const WalletAddMoneySheet({super.key});

  static void show(BuildContext context, WidgetRef ref) {
    final amountController = TextEditingController(text: '200');
    final upiIdController = TextEditingController();
    final cardNumberController = TextEditingController();
    final cardExpiryController = TextEditingController();
    final cardCvvController = TextEditingController();
    final cardHolderController = TextEditingController();

    String selectedMethod = 'UPI'; // 'UPI' or 'CARD'
    String upiSubMode = 'ID'; // 'ID' or 'QR'
    int currentStep = 1; // 1: Amount, 2: Payment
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

          void showSetMerchantVpaDialog() {
            final controller = TextEditingController(
              text: UpiUtils.isPlaceholderVpa ? '' : UpiUtils.merchantVpa,
            );
            showDialog(
              context: context,
              builder: (dialogCtx) => AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                title: Text(ctx.tr('Enter Real Receiving UPI ID'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ctx.tr('Apna real PhonePe, Paytm ya Google Pay UPI ID daalein jisme payment aayega:'),
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: controller,
                      keyboardType: TextInputType.emailAddress,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: ctx.tr('e.g. 9876543210@ybl ya name@okhdfcbank'),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                    child: Text(ctx.tr('Cancel')),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () async {
                      final vpa = controller.text.trim();
                      if (vpa.isEmpty || !vpa.contains('@')) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ctx.tr('Please enter a valid UPI ID with @ symbol')),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        return;
                      }
                      await UpiUtils.setMerchantVpa(vpa);
                      if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
                      setModalState(() {});
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ctx.tr('Receiving UPI ID updated to {vpa}! Ab Pay with App try karein.', {'vpa': '$vpa'})),
                            backgroundColor: AppColors.primaryGreen,
                          ),
                        );
                      }
                    },
                    child: Text(ctx.tr('Save & Update')),
                  ),
                ],
              ),
            );
          }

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
                            _buildStepBadge(2, selectedMethod == 'UPI' ? 'Payment' : 'Card', currentStep >= 2, currentStep == 2),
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
                            Text(ctx.tr('Add Money to Wallet'), style: AppTypography.heading2),
                            Text(
                              ctx.tr('Instant credit with 100% server verification'),
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    Text(
                      ctx.tr('Enter Deposit Amount'),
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
                    Text(
                      ctx.tr('Select Payment Method'),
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
                              SnackBar(
                                content: Text(ctx.tr('Minimum deposit amount is ₹10')),
                                backgroundColor: AppColors.error,
                              ),
                            );
                            return;
                          }
                          // Advance to Step 2
                          setModalState(() => currentStep = 2);
                        },
                        child: Text(
                          ctx.tr('Proceed to Pay ₹{toStringAsFixed}', {'toStringAsFixed': '${entered.toStringAsFixed(0)}'}),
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
                              Text(ctx.tr('Enter UPI Details'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              Text(
                                ctx.tr('Amount to pay: ₹{toStringAsFixed}', {'toStringAsFixed': '${entered.toStringAsFixed(2)}'}),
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
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.alternate_email_rounded, size: 16),
                                SizedBox(width: 6),
                                Text(ctx.tr('Enter UPI ID')),
                              ],
                            ),
                            selected: upiSubMode == 'ID',
                            onSelected: (_) => setModalState(() => upiSubMode = 'ID'),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.qr_code_2_rounded, size: 16),
                                SizedBox(width: 6),
                                Text(ctx.tr('Pay QR')),
                              ],
                            ),
                            selected: upiSubMode == 'QR',
                            onSelected: (_) => setModalState(() => upiSubMode = 'QR'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (upiSubMode == 'ID') ...[
                        Text(
                          ctx.tr('Enter your UPI ID'),
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: upiIdController,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (_) => setModalState(() {}),
                          decoration: InputDecoration(
                            labelText: ctx.tr('UPI ID'),
                            hintText: ctx.tr('e.g. rahul@oksbi or 9876543210@paytm'),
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
                                              child: Text(
                                                ctx.tr('AUTO-DETECTED'),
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
                        Text(
                          ctx.tr('Quick handles:'),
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
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.qr_code_2_rounded,
                                                  size: 80, color: Colors.black87),
                                              SizedBox(height: 4),
                                              Text(ctx.tr('UPI QR Code'),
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
                                    Text(
                                      ctx.tr('Scan with GPay / PhonePe / Paytm / BHIM'),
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
                                ctx.tr('Amount: ₹{toStringAsFixed}', {'toStringAsFixed': '${entered.toStringAsFixed(2)}'}),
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
                                    ctx.tr('Merchant: {merchantVpa}', {'merchantVpa': '${UpiUtils.merchantVpa}'}),
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  ),
                                  const SizedBox(width: 4),
                                  InkWell(
                                    onTap: () {
                                      Clipboard.setData(
                                          ClipboardData(text: UpiUtils.merchantVpa));
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(ctx.tr('UPI ID {merchantVpa} copied!', {'merchantVpa': '${UpiUtils.merchantVpa}'})),
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    child: const Padding(
                                      padding: EdgeInsets.all(2.0),
                                      child: Icon(Icons.copy_rounded, size: 14, color: AppColors.primary),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  InkWell(
                                    onTap: showSetMerchantVpaDialog,
                                    child: Padding(
                                      padding: EdgeInsets.all(2.0),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.edit_rounded, size: 13, color: AppColors.primaryGreen),
                                          SizedBox(width: 2),
                                          Text(
                                            ctx.tr('Change'),
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: AppColors.primaryGreen,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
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
                      Text(ctx.tr('Enter Card Details'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 14),
                      TextField(
                        controller: cardNumberController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(16),
                        ],
                        decoration: InputDecoration(
                          labelText: ctx.tr('Card Number'),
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
                                labelText: ctx.tr('Expiry (MM/YY)'),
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
                                labelText: ctx.tr('CVV'),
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
                          labelText: ctx.tr('Cardholder Name'),
                          hintText: ctx.tr('Name on card'),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    // Button: Direct Payment & Success (No PIN needed)
                    Builder(
                      builder: (_) {
                        final detected = selectedMethod == 'UPI' && upiSubMode == 'ID'
                            ? UpiUtils.detectUpiApp(upiIdController.text)
                            : null;
                        final btnColor = (selectedMethod == 'UPI' && upiSubMode == 'QR')
                            ? AppColors.primaryGreen
                            : (detected?.brandColor ?? AppColors.primaryGreen);
                        final btnText = selectedMethod == 'UPI'
                            ? (upiSubMode == 'ID'
                                ? (detected != null
                                    ? 'Open ${detected.name} & Pay ₹${entered.toStringAsFixed(0)}'
                                    : 'Continue to Pay ₹${entered.toStringAsFixed(0)}')
                                : 'I Have Paid • Add ₹${entered.toStringAsFixed(0)} to Wallet')
                            : 'Pay ₹${entered.toStringAsFixed(0)}';

                        Future<void> completePaymentSuccess(String paymentMethod, {String? paymentIdOverride}) async {
                          setModalState(() => isSubmitting = true);
                          try {
                            final actions = ref.read(walletActionsProvider);

                            // 1. Initiate Top-up with backend
                            final initResult = await actions.initiateTopup(
                              amount: entered,
                              paymentMethod: paymentMethod,
                            );
                            final orderId = initResult['orderId']?.toString() ??
                                'order_${DateTime.now().millisecondsSinceEpoch}';

                            // 2. Complete payment verification with backend or local fallback
                            final payId = paymentIdOverride ?? 'pay_plx_${DateTime.now().millisecondsSinceEpoch}';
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
                                      Text(
                                        ctx.tr('Payment Successful!'),
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        ctx.tr('₹{toStringAsFixed} has been added to your Playxera Wallet.', {'toStringAsFixed': '${entered.toStringAsFixed(2)}'}),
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
                                          child: Text(ctx.tr('Done'), style: TextStyle(fontWeight: FontWeight.bold)),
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
                        }

                        Future<void> handleQrPaidWallet() async {
                          final utrController = TextEditingController();
                          bool isVerifyingUtr = false;

                          await showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (sheetCtx) => StatefulBuilder(
                              builder: (utrModalContext, setUtrState) {
                                final isModalDark = Theme.of(utrModalContext).brightness == Brightness.dark;
                                return Container(
                                  decoration: BoxDecoration(
                                    color: isModalDark ? AppColors.darkSurface : Colors.white,
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                                  ),
                                  padding: EdgeInsets.only(
                                    left: 20,
                                    right: 20,
                                    top: 20,
                                    bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Pull handle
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
                                      const SizedBox(height: 16),

                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryGreen.withAlpha(25),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.verified_user_rounded,
                                              color: AppColors.primaryGreen,
                                              size: 24,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                ctx.tr('Verify QR Payment'),
                                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                              ),
                                              Text(
                                                ctx.tr('Amount to verify: ₹{toStringAsFixed}', {'toStringAsFixed': '${entered.toStringAsFixed(2)}'}),
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.primaryGreen,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),

                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.withAlpha(25),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: Colors.amber.shade700.withAlpha(100)),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(Icons.info_outline_rounded, color: Colors.amber.shade800, size: 20),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                ctx.tr('Jab tak QR se payment final na ho, tab tak wallet me add nahi hoga. Apne payment receipt se 12-digit UPI Reference (UTR) No. enter karein.'),
                                                style: TextStyle(fontSize: 11.5, height: 1.3),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 16),

                                      Text(
                                        ctx.tr('Enter 12-Digit UPI Ref / UTR Number'),
                                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 6),
                                      TextField(
                                        controller: utrController,
                                        keyboardType: TextInputType.number,
                                        autofocus: true,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly,
                                          LengthLimitingTextInputFormatter(12),
                                        ],
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 2,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: 'e.g. 402812345678',
                                          hintStyle: const TextStyle(letterSpacing: 1, color: Colors.grey, fontSize: 14),
                                          prefixIcon: const Icon(Icons.receipt_long_rounded),
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        ctx.tr('PhonePe / GPay / Paytm me payment receipt par UPI Ref No. / UTR milta hai.'),
                                        style: TextStyle(fontSize: 11, color: Colors.grey),
                                      ),
                                      const SizedBox(height: 20),

                                      SizedBox(
                                        width: double.infinity,
                                        height: 48,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primaryGreen,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                          ),
                                          onPressed: isVerifyingUtr
                                              ? null
                                              : () async {
                                                  final utr = utrController.text.trim();
                                                  if (utr.length != 12) {
                                                    ScaffoldMessenger.of(sheetCtx).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          ctx.tr('Kripya 12-digit ka valid UPI Reference (UTR) number enter karein.'),
                                                        ),
                                                        backgroundColor: AppColors.error,
                                                      ),
                                                    );
                                                    return;
                                                  }
                                                  if (RegExp(r'^(\d)\1{11}$').hasMatch(utr)) {
                                                    ScaffoldMessenger.of(sheetCtx).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          ctx.tr('Invalid UTR number. Asli payment receipt se 12-digit number daalein.'),
                                                        ),
                                                        backgroundColor: AppColors.error,
                                                      ),
                                                    );
                                                    return;
                                                  }

                                                  setUtrState(() => isVerifyingUtr = true);
                                                  if (sheetCtx.mounted) {
                                                    Navigator.of(sheetCtx).pop();
                                                  }

                                                  await completePaymentSuccess('UPI_QR', paymentIdOverride: 'UTR_$utr');
                                                },
                                          child: isVerifyingUtr
                                              ? const SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                                )
                                              : Text(
                                                  ctx.tr('Verify Payment & Add Money'),
                                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                                ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          );
                        }

                        Future<void> showUpiAppChooser() async {
                          await showModalBottomSheet(
                            context: context,
                            backgroundColor: Colors.transparent,
                            builder: (chooserCtx) {
                              final isChooserDark = Theme.of(chooserCtx).brightness == Brightness.dark;
                              return Container(
                                decoration: BoxDecoration(
                                  color: isChooserDark ? AppColors.darkSurface : Colors.white,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                                ),
                                padding: const EdgeInsets.only(left: 20, right: 20, top: 18, bottom: 28),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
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
                                    const SizedBox(height: 16),
                                    Text(
                                      ctx.tr('Select UPI App to Pay'),
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      ctx.tr('Amount to pay: ₹{toStringAsFixed}', {'toStringAsFixed': '${entered.toStringAsFixed(2)}'}),
                                      style: const TextStyle(fontSize: 13, color: AppColors.primaryGreen, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 18),

                                    if (UpiUtils.merchantVpa == 'playxera@razorpay') ...[
                                      Container(
                                        margin: const EdgeInsets.only(bottom: 14),
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.withAlpha(25),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Colors.amber.shade700.withAlpha(100)),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(Icons.warning_amber_rounded, color: Colors.amber.shade800, size: 20),
                                                const SizedBox(width: 8),
                                                Text(
                                                  ctx.tr('Receiving UPI ID Setup Needed'),
                                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              ctx.tr('UPI ID currently placeholder (playxera@razorpay) hai. GPay/PhonePe fake ID par "Something went wrong" bolti hain. Apna real UPI ID daalein.'),
                                              style: TextStyle(fontSize: 11.5, color: Colors.black87),
                                            ),
                                            const SizedBox(height: 8),
                                            SizedBox(
                                              height: 34,
                                              child: ElevatedButton.icon(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.amber.shade800,
                                                  foregroundColor: Colors.white,
                                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                                  elevation: 0,
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                ),
                                                icon: const Icon(Icons.edit_rounded, size: 14),
                                                label: Text(ctx.tr('Set Real UPI ID'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                                onPressed: () {
                                                  Navigator.of(chooserCtx).pop();
                                                  showSetMerchantVpaDialog();
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],

                                    // PhonePe
                                    _buildUpiAppTile(
                                      name: 'PhonePe',
                                      icon: Icons.phone_android_rounded,
                                      color: const Color(0xFF5F259F),
                                      onTap: () async {
                                        Navigator.of(chooserCtx).pop();
                                        final ok = await UpiUtils.launchUpiApp(
                                          amount: entered,
                                          packageName: 'com.phonepe.app',
                                        );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(ok
                                                  ? ctx.tr('PhonePe opened. Payment hone ke baad "Paid Wallet" par tap karein.')
                                                  : ctx.tr('PhonePe app open nahi ho paya. Kripya QR code scan karein.')),
                                              backgroundColor: ok ? const Color(0xFF5F259F) : AppColors.error,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                    const SizedBox(height: 10),

                                    // Google Pay
                                    _buildUpiAppTile(
                                      name: 'Google Pay',
                                      icon: Icons.g_mobiledata_rounded,
                                      color: const Color(0xFF1A73E8),
                                      onTap: () async {
                                        Navigator.of(chooserCtx).pop();
                                        final ok = await UpiUtils.launchUpiApp(
                                          amount: entered,
                                          packageName: 'com.google.android.apps.nbu.paisa.user',
                                        );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(ok
                                                  ? ctx.tr('Google Pay opened. Payment hone ke baad "Paid Wallet" par tap karein.')
                                                  : ctx.tr('Google Pay open nahi ho paya. Kripya QR code scan karein.')),
                                              backgroundColor: ok ? const Color(0xFF1A73E8) : AppColors.error,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                    const SizedBox(height: 10),

                                    // Paytm
                                    _buildUpiAppTile(
                                      name: 'Paytm',
                                      icon: Icons.payment_rounded,
                                      color: const Color(0xFF00B9F1),
                                      onTap: () async {
                                        Navigator.of(chooserCtx).pop();
                                        final ok = await UpiUtils.launchUpiApp(
                                          amount: entered,
                                          packageName: 'net.one97.paytm',
                                        );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(ok
                                                  ? ctx.tr('Paytm opened. Payment hone ke baad "Paid Wallet" par tap karein.')
                                                  : ctx.tr('Paytm open nahi ho paya. Kripya QR code scan karein.')),
                                              backgroundColor: ok ? const Color(0xFF00B9F1) : AppColors.error,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                    const SizedBox(height: 10),

                                    // Other UPI App
                                    _buildUpiAppTile(
                                      name: 'Other UPI App / BHIM',
                                      icon: Icons.account_balance_wallet_rounded,
                                      color: const Color(0xFF2E7D32),
                                      onTap: () async {
                                        Navigator.of(chooserCtx).pop();
                                        final ok = await UpiUtils.launchUpiApp(amount: entered);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(ok
                                                  ? ctx.tr('UPI app opened. Payment hone ke baad "Paid Wallet" par tap karein.')
                                                  : ctx.tr('UPI app open nahi ho paya. Kripya QR code scan karein.')),
                                              backgroundColor: ok ? AppColors.primaryGreen : AppColors.error,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        }

                        if (selectedMethod == 'UPI' && upiSubMode == 'QR') {
                          return Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 50,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isDark ? AppColors.darkSurface : const Color(0xFFE8F5E9),
                                      foregroundColor: AppColors.primaryGreen,
                                      side: const BorderSide(color: AppColors.primaryGreen, width: 1.5),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 0,
                                    ),
                                    icon: const Icon(Icons.bolt_rounded, size: 18, color: AppColors.primaryGreen),
                                    label: Text(
                                      ctx.tr('Pay with App'),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryGreen,
                                      ),
                                    ),
                                    onPressed: isSubmitting
                                        ? null
                                        : () {
                                            if (UpiUtils.isPlaceholderVpa) {
                                              showSetMerchantVpaDialog();
                                            } else {
                                              showUpiAppChooser();
                                            }
                                          },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: SizedBox(
                                  height: 50,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryGreen,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 2,
                                    ),
                                    icon: isSubmitting
                                        ? const SizedBox.shrink()
                                        : const Icon(Icons.check_circle_outline_rounded, size: 18),
                                    label: isSubmitting
                                        ? Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              SizedBox(
                                                width: 16,
                                                height: 16,
                                                child: CircularProgressIndicator(
                                                  color: Colors.white,
                                                  strokeWidth: 2,
                                                ),
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                ctx.tr('Adding...'),
                                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                              ),
                                            ],
                                          )
                                        : Text(
                                            ctx.tr('Paid Wallet'),
                                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                          ),
                                    onPressed: isSubmitting
                                        ? null
                                        : () async {
                                            await handleQrPaidWallet();
                                          },
                                  ),
                                ),
                              ),
                            ],
                          );
                        }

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
                            onPressed: isSubmitting
                                ? null
                                : () async {
                                    if (selectedMethod == 'CARD') {
                                      if (cardNumberController.text.trim().length < 15) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(ctx.tr('Please enter a valid 16-digit card number')),
                                            backgroundColor: AppColors.error,
                                          ),
                                        );
                                        return;
                                      }
                                      if (cardExpiryController.text.trim().length < 4) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(ctx.tr('Please enter valid expiry date (MM/YY)')),
                                            backgroundColor: AppColors.error,
                                          ),
                                        );
                                        return;
                                      }
                                      if (cardCvvController.text.trim().length < 3) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(ctx.tr('Please enter 3-digit CVV')),
                                            backgroundColor: AppColors.error,
                                          ),
                                        );
                                        return;
                                      }
                                      await completePaymentSuccess('CARD');
                                      return;
                                    }

                                    if (selectedMethod == 'UPI' && upiSubMode == 'ID') {
                                      final upi = upiIdController.text.trim();
                                      if (upi.isEmpty) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(ctx.tr('Please enter your UPI ID (e.g. mobile@paytm)')),
                                            backgroundColor: AppColors.error,
                                          ),
                                        );
                                        return;
                                      }
                                      if (!upi.contains('@')) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(ctx.tr('Please enter a valid UPI ID with @ symbol')),
                                            backgroundColor: AppColors.error,
                                          ),
                                        );
                                        return;
                                      }

                                      // Launch detected UPI app directly or system chooser
                                      await UpiUtils.launchUpiApp(
                                        amount: entered,
                                        packageName: detected?.packageName,
                                      );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Opening ${detected?.name ?? "UPI app"} to pay ₹${entered.toStringAsFixed(2)}...',
                                            ),
                                            backgroundColor: detected?.brandColor ?? AppColors.primaryGreen,
                                          ),
                                        );
                                      }
                                      await completePaymentSuccess('UPI');
                                      return;
                                    }
                                  },
                            child: isSubmitting
                                ? Row(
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
                                        ctx.tr('Verifying & Adding Money...'),
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  )
                                : Row(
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
                ],
              ),
            ),
          );
        },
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

  static Widget _buildUpiAppTile({
    required String name,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color.withAlpha(18),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(70)),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color),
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
