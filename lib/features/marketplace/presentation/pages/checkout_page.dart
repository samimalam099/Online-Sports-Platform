import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/shipping_address.dart';
import '../providers/marketplace_providers.dart';
import '../../../payments/presentation/providers/payment_providers.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final TextEditingController _couponController = TextEditingController();
  String? _appliedCoupon;
  int _couponDiscountInPaise = 0;
  bool _isApplyingCoupon = false;
  String? _couponError;

  bool _useWallet = false;
  String _selectedPaymentMethod = 'WALLET';

  List<ShippingAddress> _savedAddresses = [];
  ShippingAddress? _selectedAddress;
  bool _isLoadingAddresses = true;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  Future<void> _loadAddresses() async {
    try {
      final remoteDs = ref.read(marketplaceRemoteDataSourceProvider);
      final addrs = await remoteDs.getAddresses('current_user');
      if (mounted) {
        setState(() {
          _savedAddresses = addrs;
          if (addrs.isNotEmpty) {
            _selectedAddress = addrs.firstWhere((a) => a.isDefault, orElse: () => addrs.first);
            ref.read(checkoutNotifierProvider.notifier).selectAddress(_selectedAddress!);
          } else {
            // Default placeholder address
            _selectedAddress = const ShippingAddress(
              id: 'addr_default',
              userId: 'current_user',
              name: 'Sports Fan',
              phone: '+91 9876543210',
              addressLine1: 'Flat 402, Highrise Sports Enclave',
              city: 'Bengaluru',
              state: 'Karnataka',
              postalCode: '560038',
              isDefault: true,
            );
            ref.read(checkoutNotifierProvider.notifier).selectAddress(_selectedAddress!);
          }
          _isLoadingAddresses = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingAddresses = false);
    }
  }

  void _showAddAddressDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addr1Ctrl = TextEditingController();
    final addr2Ctrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final stateCtrl = TextEditingController();
    final pinCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Add Delivery Address'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name *', isDense: true),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Mobile Number *', isDense: true),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: addr1Ctrl,
                  decoration: const InputDecoration(labelText: 'Address Line 1 (House/Street) *', isDense: true),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: addr2Ctrl,
                  decoration: const InputDecoration(labelText: 'Landmark / Area (Optional)', isDense: true),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: cityCtrl,
                        decoration: const InputDecoration(labelText: 'City *', isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: stateCtrl,
                        decoration: const InputDecoration(labelText: 'State *', isDense: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: pinCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(labelText: 'PIN Code *', counterText: '', isDense: true),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.isEmpty ||
                    phoneCtrl.text.isEmpty ||
                    addr1Ctrl.text.isEmpty ||
                    cityCtrl.text.isEmpty ||
                    pinCtrl.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all required fields')),
                  );
                  return;
                }

                Navigator.pop(ctx);
                final newAddr = ShippingAddress(
                  id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
                  userId: 'current_user',
                  name: nameCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  addressLine1: addr1Ctrl.text.trim(),
                  addressLine2: addr2Ctrl.text.trim(),
                  city: cityCtrl.text.trim(),
                  state: stateCtrl.text.trim(),
                  postalCode: pinCtrl.text.trim(),
                  country: 'India',
                  isDefault: true,
                );

                final saved = await ref.read(marketplaceRemoteDataSourceProvider).addAddress(newAddr);
                setState(() {
                  _savedAddresses.insert(0, saved);
                  _selectedAddress = saved;
                });
                ref.read(checkoutNotifierProvider.notifier).selectAddress(saved);
              },
              child: const Text('Save Address'),
            ),
          ],
        );
      },
    );
  }

  void _applyCoupon(int subtotalPaise) {
    final code = _couponController.text.trim().toUpperCase();
    if (code.isEmpty) return;

    setState(() {
      _isApplyingCoupon = true;
      _couponError = null;
    });

    if (code == 'PLAY10') {
      final discount = ((subtotalPaise * 0.1).round()).clamp(0, 50000); // 10% up to ₹500
      setState(() {
        _appliedCoupon = code;
        _couponDiscountInPaise = discount;
        _isApplyingCoupon = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Coupon PLAY10 applied! Saved ₹${(discount / 100).toStringAsFixed(0)}'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (code == 'PLAYXERA' && subtotalPaise >= 99900) {
      setState(() {
        _appliedCoupon = code;
        _couponDiscountInPaise = 10000; // ₹100
        _isApplyingCoupon = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Coupon PLAYXERA applied! Saved ₹100'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (code == 'FIRSTSPORTS') {
      final discount = ((subtotalPaise * 0.15).round()).clamp(0, 30000); // 15% up to ₹300
      setState(() {
        _appliedCoupon = code;
        _couponDiscountInPaise = discount;
        _isApplyingCoupon = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Coupon FIRSTSPORTS applied! Saved ₹${(discount / 100).toStringAsFixed(0)}'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      setState(() {
        _couponError = 'Invalid or expired promo code';
        _isApplyingCoupon = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final checkoutState = ref.watch(checkoutNotifierProvider);
    final cartAsync = ref.watch(cartNotifierProvider);
    final walletAsync = ref.watch(userWalletProvider);

    final walletBalanceInRupees = walletAsync.when(
      data: (wallet) => wallet.balanceInRupees,
      loading: () => 0.0,
      error: (_, __) => 0.0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout & Order Summary'),
      ),
      body: cartAsync.when(
        data: (cartItems) {
          if (cartItems.isEmpty) {
            return const Center(child: Text('No items in cart for checkout.'));
          }

          var subtotalPaise = 0;
          for (final i in cartItems) {
            subtotalPaise += i.subtotalInPaise;
          }
          final deliveryFeePaise = subtotalPaise >= 99900 ? 0 : 4900;
          final taxPaise = (subtotalPaise * 0.05).round(); // 5% GST
          final discountPaise = _couponDiscountInPaise;

          final totalBeforeWalletPaise = (subtotalPaise + deliveryFeePaise + taxPaise - discountPaise).clamp(0, 999999999);

          // Calculate wallet deduction
          final walletBalancePaise = (walletBalanceInRupees * 100).round();
          int walletDeductionPaise = 0;
          if (_selectedPaymentMethod == 'WALLET') {
            walletDeductionPaise = totalBeforeWalletPaise.clamp(0, walletBalancePaise);
          } else if (_useWallet && walletBalancePaise > 0) {
            walletDeductionPaise = totalBeforeWalletPaise.clamp(0, walletBalancePaise);
          }

          final finalPayablePaise = (totalBeforeWalletPaise - walletDeductionPaise).clamp(0, 999999999);

          return SingleChildScrollView(
            padding: AppSpacing.insetAllLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Error Alert Banner
                if (checkoutState.error != null) ...[
                  Container(
                    padding: AppSpacing.insetAllMd,
                    decoration: BoxDecoration(
                      color: AppColors.error.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.error),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.error),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            checkoutState.error!,
                            style: const TextStyle(color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.gapMd,
                ],

                // 1. Delivery Address Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('1. Delivery Address', style: AppTypography.h2),
                    TextButton.icon(
                      icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                      label: const Text('Add New'),
                      onPressed: () => _showAddAddressDialog(context),
                    ),
                  ],
                ),
                AppSpacing.gapSm,

                if (_isLoadingAddresses)
                  const Center(child: CircularProgressIndicator())
                else if (_selectedAddress != null)
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: AppSpacing.insetAllMd,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_selectedAddress!.name, style: AppTypography.h3),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(20),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'Deliver Here',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          AppSpacing.gapXs,
                          Text(_selectedAddress!.formattedAddress, style: AppTypography.bodyMedium),
                          const SizedBox(height: 4),
                          Text('Contact: ${_selectedAddress!.phone}', style: AppTypography.caption),
                        ],
                      ),
                    ),
                  ),
                AppSpacing.gapLg,

                // 2. Order Items Summary
                Text('2. Ordered Products (${cartItems.length})', style: AppTypography.h2),
                AppSpacing.gapSm,
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: cartItems.map((item) {
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            width: 48,
                            height: 48,
                            color: Colors.grey.shade100,
                            child: Image.network(
                              item.productSnapshot.primaryImageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.sports_baseball_rounded,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        title: Text(item.productSnapshot.name, style: AppTypography.h3),
                        subtitle: Text(
                          '${item.variantSnapshot != null ? "Variant: ${item.variantSnapshot!.name} • " : ""}Qty: ${item.quantity}',
                          style: AppTypography.caption,
                        ),
                        trailing: Text(
                          '₹${item.subtotalInRupees.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                AppSpacing.gapLg,

                // 3. Coupon & Promo Code Section
                Text('3. Promo Code & Offers', style: AppTypography.h2),
                AppSpacing.gapSm,
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: AppSpacing.insetAllMd,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _couponController,
                                textCapitalization: TextCapitalization.characters,
                                decoration: InputDecoration(
                                  hintText: 'Enter code (e.g. PLAY10, PLAYXERA)',
                                  isDense: true,
                                  border: const OutlineInputBorder(),
                                  errorText: _couponError,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _isApplyingCoupon ? null : () => _applyCoupon(subtotalPaise),
                              child: _isApplyingCoupon
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Text('Apply'),
                            ),
                          ],
                        ),
                        if (_appliedCoupon != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.check_circle, color: Colors.green, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                'Applied $_appliedCoupon: Saved ₹${(_couponDiscountInPaise / 100).toStringAsFixed(0)}',
                                style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _appliedCoupon = null;
                                    _couponDiscountInPaise = 0;
                                    _couponController.clear();
                                  });
                                },
                                child: const Text('Remove', style: TextStyle(fontSize: 11, color: Colors.red)),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,

                // 4. Payment Method Selection
                Text('4. Payment Method', style: AppTypography.h2),
                AppSpacing.gapSm,

                // Playxera Wallet Option Card
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: _selectedPaymentMethod == 'WALLET' ? AppColors.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: RadioListTile<String>(
                    value: 'WALLET',
                    groupValue: _selectedPaymentMethod,
                    onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                    title: Row(
                      children: [
                        const Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary, size: 22),
                        const SizedBox(width: 8),
                        const Text('Playxera Wallet', style: TextStyle(fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: walletBalanceInRupees >= (totalBeforeWalletPaise / 100)
                                ? Colors.green.withAlpha(20)
                                : Colors.orange.withAlpha(20),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Balance: ₹${walletBalanceInRupees.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: walletBalanceInRupees >= (totalBeforeWalletPaise / 100)
                                  ? Colors.green.shade800
                                  : Colors.orange.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    subtitle: Text(
                      walletBalanceInRupees >= (totalBeforeWalletPaise / 100)
                          ? 'Sufficient balance for instant 1-click checkout'
                          : 'Shortfall: ₹${((totalBeforeWalletPaise / 100) - walletBalanceInRupees).toStringAsFixed(0)}. Choose UPI or COD.',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ),

                // UPI Option
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: _selectedPaymentMethod == 'UPI' ? AppColors.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: RadioListTile<String>(
                    value: 'UPI',
                    groupValue: _selectedPaymentMethod,
                    onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                    title: const Text('UPI (Google Pay, PhonePe, Paytm)', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Instant gateway payment via any UPI app', style: TextStyle(fontSize: 11)),
                  ),
                ),

                // Cards Option
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: _selectedPaymentMethod == 'CARD' ? AppColors.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: RadioListTile<String>(
                    value: 'CARD',
                    groupValue: _selectedPaymentMethod,
                    onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                    title: const Text('Debit / Credit Card', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Visa, MasterCard, RuPay, Maestro', style: TextStyle(fontSize: 11)),
                  ),
                ),

                // COD Option
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: _selectedPaymentMethod == 'COD' ? AppColors.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: RadioListTile<String>(
                    value: 'COD',
                    groupValue: _selectedPaymentMethod,
                    onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                    title: const Text('Cash on Delivery (COD)', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Pay cash or UPI to delivery executive', style: TextStyle(fontSize: 11)),
                  ),
                ),
                AppSpacing.gapLg,

                // 5. Price Breakdown Summary Card
                Text('5. Payment Breakdown', style: AppTypography.h2),
                AppSpacing.gapSm,
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: AppSpacing.insetAllMd,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Items Subtotal', style: AppTypography.caption),
                            Text('₹${(subtotalPaise / 100.0).toStringAsFixed(0)}'),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Delivery Charges', style: AppTypography.caption),
                            Text(
                              deliveryFeePaise == 0 ? 'FREE' : '₹${(deliveryFeePaise / 100.0).toStringAsFixed(0)}',
                              style: TextStyle(
                                color: deliveryFeePaise == 0 ? Colors.green : Colors.black,
                                fontWeight: deliveryFeePaise == 0 ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('GST & Taxes (5%)', style: AppTypography.caption),
                            Text('₹${(taxPaise / 100.0).toStringAsFixed(0)}'),
                          ],
                        ),
                        if (_couponDiscountInPaise > 0) ...[
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Coupon Discount ($_appliedCoupon)', style: const TextStyle(color: Colors.green, fontSize: 12)),
                              Text('-₹${(_couponDiscountInPaise / 100.0).toStringAsFixed(0)}',
                                  style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                        if (walletDeductionPaise > 0) ...[
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Wallet Balance Applied', style: TextStyle(color: AppColors.primary, fontSize: 12)),
                              Text('-₹${(walletDeductionPaise / 100.0).toStringAsFixed(0)}',
                                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Final Payable Amount', style: AppTypography.h2),
                            Text(
                              '₹${(finalPayablePaise / 100.0).toStringAsFixed(0)}',
                              style: AppTypography.h1.copyWith(
                                color: AppColors.primary,
                                fontSize: 22,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                AppSpacing.gapLg,

                // Place Order Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: checkoutState.isProcessing
                        ? null
                        : () async {
                            if (_selectedAddress == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please select or add a delivery address')),
                              );
                              return;
                            }

                            // If wallet chosen with insufficient balance
                            if (_selectedPaymentMethod == 'WALLET' && walletBalanceInRupees < (totalBeforeWalletPaise / 100)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Insufficient wallet balance. Please select UPI, Card, or COD.'),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                              return;
                            }

                            ref.read(checkoutNotifierProvider.notifier).selectPaymentMethod(_selectedPaymentMethod);

                            final order = await ref.read(checkoutNotifierProvider.notifier).placeOrderAndPay();

                            if (order != null && context.mounted) {
                              ref.invalidate(userWalletProvider);
                              ref.invalidate(cartNotifierProvider);
                              context.go(
                                AppRoutes.orderConfirmation.replaceAll(':id', order.id),
                              );
                            }
                          },
                    child: checkoutState.isProcessing
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                          )
                        : Text(
                            _selectedPaymentMethod == 'COD'
                                ? 'Place Order (Pay ₹${(finalPayablePaise / 100.0).toStringAsFixed(0)} on Delivery)'
                                : 'Pay ₹${(finalPayablePaise / 100.0).toStringAsFixed(0)} & Confirm Order',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
