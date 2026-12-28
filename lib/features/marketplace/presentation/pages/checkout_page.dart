import 'package:flutter/material.dart';
import '../../../../core/widgets/app_error_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../domain/entities/shipping_address.dart';
import '../providers/marketplace_providers.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../../../payments/presentation/widgets/wallet_pin_dialog.dart';
import '../widgets/checkout_address_section.dart';
import '../widgets/checkout_order_summary_section.dart';
import '../widgets/checkout_payment_method_section.dart';

import '../../../../core/localization/app_localizations.dart';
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

  String _selectedPaymentMethod = 'COD';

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
            _selectedAddress = null;
          }
          _isLoadingAddresses = false;
        });

        // If no address is found, prompt user to add their address (Flipkart style)
        if (addrs.isEmpty && mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showAddressFormModal(context);
          });
        }
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingAddresses = false);
    }
  }

  void _showAddressSelectorSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.82,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        ctx.tr('Select Delivery Address'),
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(20),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add, color: AppColors.primary),
                    ),
                    title: Text(
                      ctx.tr('Add a new address'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _showAddressFormModal(context);
                    },
                  ),
                  const Divider(),
                  if (_savedAddresses.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text(ctx.tr('No addresses saved yet.'))),
                    )
                  else
                    Expanded(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _savedAddresses.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (ctx, i) {
                          final addr = _savedAddresses[i];
                          final isSelected = _selectedAddress?.id == addr.id;

                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedAddress = addr;
                              });
                              ref.read(checkoutNotifierProvider.notifier).selectAddress(addr);
                              Navigator.pop(ctx);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Radio<String>(
                                    value: addr.id,
                                    groupValue: _selectedAddress?.id,
                                    activeColor: AppColors.primary,
                                    onChanged: (val) {
                                      setState(() {
                                        _selectedAddress = addr;
                                      });
                                      ref.read(checkoutNotifierProvider.notifier).selectAddress(addr);
                                      Navigator.pop(ctx);
                                    },
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              addr.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade200,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                addr.addressType.toUpperCase(),
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.grey.shade800,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          addr.formattedAddress,
                                          style: TextStyle(
                                            color: Colors.grey.shade700,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          ctx.tr('Phone: {phone}', {'phone': '${addr.phone}'}),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        if (isSelected) ...[
                                          const SizedBox(height: 8),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.primary,
                                              foregroundColor: Colors.white,
                                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                              minimumSize: Size.zero,
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            ),
                                            onPressed: () => Navigator.pop(ctx),
                                            child: Text(ctx.tr('Deliver to this address')),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (c) => AlertDialog(
                                          title: Text(c.tr('Delete Address?')),
                                          content: Text(c.tr('Are you sure you want to remove this delivery address?')),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.tr('Cancel'))),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                                              onPressed: () => Navigator.pop(c, true),
                                              child: Text(c.tr('Delete')),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (confirm == true) {
                                        await ref.read(marketplaceRemoteDataSourceProvider).deleteAddress(addr.id);
                                        setState(() {
                                          _savedAddresses.removeWhere((a) => a.id == addr.id);
                                          if (_selectedAddress?.id == addr.id) {
                                            _selectedAddress = _savedAddresses.isNotEmpty ? _savedAddresses.first : null;
                                            if (_selectedAddress != null) {
                                              ref.read(checkoutNotifierProvider.notifier).selectAddress(_selectedAddress!);
                                            }
                                          }
                                        });
                                        setModalState(() {});
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showAddressFormModal(BuildContext context, {ShippingAddress? editAddress}) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: editAddress?.name ?? '');
    final phoneCtrl = TextEditingController(text: editAddress?.phone ?? '');
    final pinCtrl = TextEditingController(text: editAddress?.postalCode ?? '');
    final addr1Ctrl = TextEditingController(text: editAddress?.addressLine1 ?? '');
    final addr2Ctrl = TextEditingController(text: editAddress?.addressLine2 ?? '');
    final landmarkCtrl = TextEditingController(text: editAddress?.landmark ?? '');
    final cityCtrl = TextEditingController(text: editAddress?.city ?? '');
    final stateCtrl = TextEditingController(text: editAddress?.state ?? '');
    String addressType = editAddress?.addressType ?? 'HOME';
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setFormState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 16,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            editAddress == null ? ctx.tr('Add Delivery Address') : ctx.tr('Edit Delivery Address'),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const Divider(),
                      const SizedBox(height: 8),

                      // Full Name
                      TextFormField(
                        controller: nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: ctx.tr('Full Name *'),
                          hintText: ctx.tr('Enter your full name'),
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter full name' : null,
                      ),
                      const SizedBox(height: 12),

                      // Mobile Number & Pincode
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              controller: phoneCtrl,
                              keyboardType: TextInputType.phone,
                              maxLength: 10,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration: InputDecoration(
                                labelText: ctx.tr('10-Digit Mobile *'),
                                prefixText: '+91 ',
                                border: OutlineInputBorder(),
                                counterText: '',
                                isDense: true,
                              ),
                              validator: (v) {
                                if (v == null || v.trim().length != 10) {
                                  return 'Enter 10 digits';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: pinCtrl,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration: InputDecoration(
                                labelText: ctx.tr('Pincode *'),
                                border: OutlineInputBorder(),
                                counterText: '',
                                isDense: true,
                              ),
                              validator: (v) {
                                if (v == null || v.trim().length != 6) {
                                  return 'Enter 6 digits';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Flat, House No, Building
                      TextFormField(
                        controller: addr1Ctrl,
                        decoration: InputDecoration(
                          labelText: ctx.tr('Flat, House No., Building, Apartment *'),
                          hintText: ctx.tr('e.g. Flat 304, Green Heights'),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter house/building' : null,
                      ),
                      const SizedBox(height: 12),

                      // Area, Street, Sector
                      TextFormField(
                        controller: addr2Ctrl,
                        decoration: InputDecoration(
                          labelText: ctx.tr('Area, Colony, Street, Sector *'),
                          hintText: ctx.tr('e.g. 100ft Road, Indiranagar'),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter area/colony' : null,
                      ),
                      const SizedBox(height: 12),

                      // Landmark (Optional)
                      TextFormField(
                        controller: landmarkCtrl,
                        decoration: InputDecoration(
                          labelText: ctx.tr('Landmark (Optional)'),
                          hintText: ctx.tr('e.g. Near Apollo Pharmacy, Behind City Mall'),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // City & State
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: cityCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: InputDecoration(
                                labelText: ctx.tr('Town / City *'),
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter city' : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: stateCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: InputDecoration(
                                labelText: ctx.tr('State *'),
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter state' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Address Type (Home vs Work)
                      Text(
                        ctx.tr('Address Type'),
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.home_outlined, size: 16),
                                SizedBox(width: 4),
                                Text(ctx.tr('Home (All day)')),
                              ],
                            ),
                            selected: addressType == 'HOME',
                            onSelected: (selected) {
                              if (selected) setFormState(() => addressType = 'HOME');
                            },
                          ),
                          ChoiceChip(
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.work_outline, size: 16),
                                SizedBox(width: 4),
                                Text(ctx.tr('Work (10 AM - 5 PM)')),
                              ],
                            ),
                            selected: addressType == 'WORK',
                            onSelected: (selected) {
                              if (selected) setFormState(() => addressType = 'WORK');
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: isSaving
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  setFormState(() => isSaving = true);
                                  final messenger = ScaffoldMessenger.of(context);
                                  final navigator = Navigator.of(ctx);

                                  try {
                                    final newAddr = ShippingAddress(
                                      id: editAddress?.id ?? 'addr_${DateTime.now().millisecondsSinceEpoch}',
                                      userId: 'current_user',
                                      name: nameCtrl.text.trim(),
                                      phone: phoneCtrl.text.trim(),
                                      addressLine1: addr1Ctrl.text.trim(),
                                      addressLine2: addr2Ctrl.text.trim(),
                                      landmark: landmarkCtrl.text.trim().isNotEmpty ? landmarkCtrl.text.trim() : null,
                                      city: cityCtrl.text.trim(),
                                      state: stateCtrl.text.trim(),
                                      postalCode: pinCtrl.text.trim(),
                                      country: 'India',
                                      isDefault: true,
                                      addressType: addressType,
                                    );

                                    final saved = await ref.read(marketplaceRemoteDataSourceProvider).addAddress(newAddr);
                                    if (mounted) {
                                      setState(() {
                                        _savedAddresses.removeWhere((a) => a.id == saved.id);
                                        _savedAddresses.insert(0, saved);
                                        _selectedAddress = saved;
                                      });
                                      ref.read(checkoutNotifierProvider.notifier).selectAddress(saved);
                                      navigator.pop();
                                      messenger.showSnackBar(
                                        SnackBar(
                                          content: Text(ctx.tr('Delivery address saved successfully!')),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    setFormState(() => isSaving = false);
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(ctx.tr('Failed to save address: {e}', {'e': '$e'})),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                  }
                                },
                          child: isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : Text(
                                  ctx.tr('SAVE AND DELIVER HERE'),
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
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
          content: Text(context.tr('Coupon PLAY10 applied! Saved ₹{toStringAsFixed}', {'toStringAsFixed': '${(discount / 100).toStringAsFixed(0)}'})),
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
        SnackBar(
          content: Text(context.tr('Coupon PLAYXERA applied! Saved ₹100')),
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
          content: Text(context.tr('Coupon FIRSTSPORTS applied! Saved ₹{toStringAsFixed}', {'toStringAsFixed': '${(discount / 100).toStringAsFixed(0)}'})),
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
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(context.tr('Order Summary & Checkout')),
        elevation: 1,
      ),
      body: cartAsync.when(
        data: (cartItems) {
          if (cartItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.remove_shopping_cart_outlined, size: 72, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(context.tr('Your cart is empty'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => context.pop(),
                    child: Text(context.tr('Explore Sports Gear')),
                  ),
                ],
              ),
            );
          }

          var subtotalPaise = 0;
          var originalSubtotalPaise = 0;
          for (final i in cartItems) {
            subtotalPaise += i.subtotalInPaise;
            final origPaise = (i.productSnapshot.compareAtPriceInPaise ?? i.unitPriceInPaise) * i.quantity;
            originalSubtotalPaise += origPaise;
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
          }

          final finalPayablePaise = (totalBeforeWalletPaise - walletDeductionPaise).clamp(0, 999999999);
          final totalSavingsPaise = (originalSubtotalPaise - subtotalPaise) + discountPaise + (deliveryFeePaise == 0 ? 4900 : 0);

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Steps Indicator (Flipkart style)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStepItem(number: '1', title: context.tr('Address'), isActive: true, isDone: _selectedAddress != null),
                            Container(width: 32, height: 1.5, color: Colors.grey.shade300),
                            _buildStepItem(number: '2', title: context.tr('Summary'), isActive: true, isDone: true),
                            Container(width: 32, height: 1.5, color: Colors.grey.shade300),
                            _buildStepItem(number: '3', title: context.tr('Payment'), isActive: true, isDone: false),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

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
                                  style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // ============================================
                      // 1. FLIPKART STYLE DELIVERY ADDRESS CARD
                      // ============================================
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 20),
                                    const SizedBox(width: 6),
                                    Text(
                                      context.tr('Deliver to:'),
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                    ),
                                    if (_selectedAddress != null) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade200,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          _selectedAddress!.addressType.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.grey.shade800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    side: const BorderSide(color: AppColors.primary),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  ),
                                  onPressed: () {
                                    if (_savedAddresses.isEmpty) {
                                      _showAddressFormModal(context);
                                    } else {
                                      _showAddressSelectorSheet(context);
                                    }
                                  },
                                  child: Text(_selectedAddress == null ? context.tr('ADD ADDRESS') : context.tr('CHANGE')),
                                ),
                              ],
                            ),
                            const Divider(height: 20),
                            if (_isLoadingAddresses)
                              const Padding(
                                padding: EdgeInsets.all(12),
                                child: Center(child: CircularProgressIndicator()),
                              )
                            else if (_selectedAddress != null) ...[
                              Row(
                                children: [
                                  Text(
                                    _selectedAddress!.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _selectedAddress!.postalCode,
                                    style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _selectedAddress!.formattedAddress,
                                style: TextStyle(color: Colors.grey.shade800, fontSize: 13, height: 1.3),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                context.tr('Mobile: {phone}', {'phone': '${_selectedAddress!.phone}'}),
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                              ),
                            ] else ...[
                              Row(
                                children: [
                                  Icon(Icons.warning_amber_rounded, color: Colors.orange.shade800, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      context.tr('No address selected. Please add your delivery address.'),
                                      style: TextStyle(color: Colors.black87, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                                  label: Text(context.tr('Add Delivery Address')),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () => _showAddressFormModal(context),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ============================================
                      // 2. ORDER ITEMS SUMMARY
                      // ============================================
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  context.tr('Order Items ({length})', {'length': '${cartItems.length}'}),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                Row(
                                  children: [
                                    Icon(Icons.local_shipping_outlined, color: Colors.green, size: 16),
                                    SizedBox(width: 4),
                                    Text(
                                      context.tr('Delivery in 3-5 days'),
                                      style: TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const Divider(height: 16),
                            ...cartItems.map((item) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        width: 64,
                                        height: 64,
                                        color: Colors.grey.shade100,
                                        child: Image.network(
                                          item.productSnapshot.primaryImageUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => const Icon(
                                            Icons.sports_baseball_rounded,
                                            color: AppColors.primary,
                                            size: 32,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.productSnapshot.name,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          if (item.variantSnapshot != null)
                                            Text(
                                              context.tr('Size/Option: {name}', {'name': '${item.variantSnapshot!.name}'}),
                                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                            ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Text(
                                                '₹${item.subtotalInRupees.toStringAsFixed(0)}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15,
                                                  color: Colors.black,
                                                ),
                                              ),
                                              if (item.productSnapshot.compareAtPriceInRupees != null &&
                                                  item.productSnapshot.compareAtPriceInRupees! > item.unitPriceInRupees) ...[
                                                const SizedBox(width: 6),
                                                Text(
                                                  '₹${(item.productSnapshot.compareAtPriceInRupees! * item.quantity).toStringAsFixed(0)}',
                                                  style: TextStyle(
                                                    decoration: TextDecoration.lineThrough,
                                                    color: Colors.grey.shade500,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                              const Spacer(),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade200,
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  context.tr('Qty: {quantity}', {'quantity': '${item.quantity}'}),
                                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ============================================
                      // 3. COUPONS & PROMOS
                      // ============================================
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.local_offer_outlined, color: AppColors.primary, size: 20),
                                SizedBox(width: 6),
                                Text(
                                  context.tr('Coupons & Offers'),
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _couponController,
                                    textCapitalization: TextCapitalization.characters,
                                    decoration: InputDecoration(
                                      hintText: context.tr('Enter promo code (e.g. PLAY10)'),
                                      isDense: true,
                                      border: const OutlineInputBorder(),
                                      errorText: _couponError,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  ),
                                  onPressed: _isApplyingCoupon ? null : () => _applyCoupon(subtotalPaise),
                                  child: _isApplyingCoupon
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                        )
                                      : Text(context.tr('APPLY')),
                                ),
                              ],
                            ),
                            if (_appliedCoupon != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.green.withAlpha(20),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.check_circle, color: Colors.green, size: 16),
                                    const SizedBox(width: 6),
                                    Text(
                                      context.tr('Coupon "{appliedCoupon}" applied: Saved ₹{toStringAsFixed}!', {'appliedCoupon': '$_appliedCoupon', 'toStringAsFixed': '${(_couponDiscountInPaise / 100).toStringAsFixed(0)}'}),
                                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                    const Spacer(),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _appliedCoupon = null;
                                          _couponDiscountInPaise = 0;
                                          _couponController.clear();
                                        });
                                      },
                                      child: Text(context.tr('Remove'), style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ============================================
                      // 4. PAYMENT OPTIONS
                      // ============================================
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.payment_rounded, color: AppColors.primary, size: 20),
                                SizedBox(width: 6),
                                Text(
                                  context.tr('Payment Options'),
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                              ],
                            ),
                            const Divider(height: 16),

                            // Option: COD (Cash on Delivery)
                            _buildPaymentTile(
                              value: 'COD',
                              icon: Icons.payments_outlined,
                              title: context.tr('Cash on Delivery (COD)'),
                              subtitle: context.tr('Pay via cash or UPI to delivery agent at your door'),
                              badgeText: context.tr('POPULAR'),
                              badgeColor: Colors.blue,
                            ),

                            // Option: Playxera Wallet
                            _buildPaymentTile(
                              value: 'WALLET',
                              icon: Icons.account_balance_wallet_rounded,
                              title: context.tr('Playxera Wallet'),
                              subtitle: walletBalanceInRupees >= (totalBeforeWalletPaise / 100)
                                  ? context.tr('Sufficient balance. Instant 1-click order confirmation.')
                                  : context.tr('Balance: ₹{toStringAsFixed}. Need ₹{toStringAsFixed2}.', {'toStringAsFixed': '${walletBalanceInRupees.toStringAsFixed(0)}', 'toStringAsFixed2': '${(totalBeforeWalletPaise / 100).toStringAsFixed(0)}'}),
                              badgeText: '₹${walletBalanceInRupees.toStringAsFixed(0)}',
                              badgeColor: walletBalanceInRupees >= (totalBeforeWalletPaise / 100) ? Colors.green : Colors.orange,
                            ),

                            // Option: UPI
                            _buildPaymentTile(
                              value: 'UPI',
                              icon: Icons.qr_code_2_rounded,
                              title: context.tr('UPI (GPay, PhonePe, Paytm, BHIM)'),
                              subtitle: context.tr('Fast and secure payment directly from your bank'),
                            ),

                            // Option: Cards
                            _buildPaymentTile(
                              value: 'CARD',
                              icon: Icons.credit_card_rounded,
                              title: context.tr('Credit / Debit / ATM Card'),
                              subtitle: context.tr('Visa, MasterCard, RuPay, Maestro'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ============================================
                      // 5. PRICE DETAILS (FLIPKART CARD)
                      // ============================================
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('PRICE DETAILS'),
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey),
                            ),
                            const Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(context.tr('Price ({length} items)', {'length': '${cartItems.length}'}), style: const TextStyle(fontSize: 14)),
                                Text('₹${(originalSubtotalPaise / 100.0).toStringAsFixed(0)}', style: const TextStyle(fontSize: 14)),
                              ],
                            ),
                            if (originalSubtotalPaise > subtotalPaise) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(context.tr('Product Discount'), style: TextStyle(fontSize: 14)),
                                  Text(
                                    '-₹${((originalSubtotalPaise - subtotalPaise) / 100.0).toStringAsFixed(0)}',
                                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(context.tr('Delivery Charges'), style: TextStyle(fontSize: 14)),
                                Text(
                                  deliveryFeePaise == 0 ? context.tr('FREE') : '₹${(deliveryFeePaise / 100.0).toStringAsFixed(0)}',
                                  style: TextStyle(
                                    color: deliveryFeePaise == 0 ? Colors.green : Colors.black,
                                    fontWeight: deliveryFeePaise == 0 ? FontWeight.bold : FontWeight.normal,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(context.tr('Taxes & GST (5%)'), style: TextStyle(fontSize: 14)),
                                Text('₹${(taxPaise / 100.0).toStringAsFixed(0)}', style: const TextStyle(fontSize: 14)),
                              ],
                            ),
                            if (_couponDiscountInPaise > 0) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(context.tr('Coupon Discount ({appliedCoupon})', {'appliedCoupon': '$_appliedCoupon'}), style: const TextStyle(color: Colors.green, fontSize: 14)),
                                  Text(
                                    '-₹${(_couponDiscountInPaise / 100.0).toStringAsFixed(0)}',
                                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                ],
                              ),
                            ],
                            if (walletDeductionPaise > 0) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(context.tr('Wallet Balance Applied'), style: TextStyle(color: AppColors.primary, fontSize: 14)),
                                  Text(
                                    '-₹${(walletDeductionPaise / 100.0).toStringAsFixed(0)}',
                                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                ],
                              ),
                            ],
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  context.tr('Total Amount'),
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                Text(
                                  '₹${(finalPayablePaise / 100.0).toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            if (totalSavingsPaise > 0) ...[
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.green.withAlpha(20),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  context.tr('You will save ₹{toStringAsFixed} on this order!', {'toStringAsFixed': '${(totalSavingsPaise / 100.0).toStringAsFixed(0)}'}),
                                  style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold, fontSize: 13),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // ============================================
              // FLIPKART FIXED BOTTOM ACTION BAR
              // ============================================
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(15),
                      blurRadius: 8,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '₹${(finalPayablePaise / 100.0).toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            _selectedPaymentMethod == 'COD' ? context.tr('Pay on Delivery') : context.tr('Pay Online'),
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: checkoutState.isProcessing
                                ? null
                                : () async {
                                    // 1. Validation: Ensure address exists
                                    if (_selectedAddress == null) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(context.tr('Please add or select a delivery address to proceed!')),
                                          backgroundColor: AppColors.error,
                                        ),
                                      );
                                      _showAddressFormModal(context);
                                      return;
                                    }

                                    // 2. Validation: Wallet check
                                    if (_selectedPaymentMethod == 'WALLET' &&
                                        walletBalanceInRupees < (totalBeforeWalletPaise / 100)) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(context.tr('Insufficient wallet balance. Please select COD, UPI or Card.')),
                                          backgroundColor: AppColors.error,
                                        ),
                                      );
                                      return;
                                    }

                                    ref.read(checkoutNotifierProvider.notifier).selectPaymentMethod(_selectedPaymentMethod);

                                    // Prompt PIN if paying online or with wallet
                                    if (_selectedPaymentMethod != 'COD') {
                                      final orderAmount = (totalBeforeWalletPaise / 100).toDouble();
                                      final pinOk = await WalletPinDialog.promptPinIfRequired(
                                        context,
                                        ref,
                                        amount: orderAmount,
                                        title: 'Authorize Order Payment',
                                        subtitle: 'Enter your 4-digit Security PIN to confirm marketplace order',
                                      );
                                      if (!pinOk) return;
                                    }

                                    final order = await ref.read(checkoutNotifierProvider.notifier).placeOrderAndPay();

                                    if (order != null && context.mounted) {
                                      ref.invalidate(userWalletProvider);
                                      ref.invalidate(cartNotifierProvider);
                                      ref.invalidate(marketplaceOrdersProvider);
                                      context.go(
                                        AppRoutes.orderConfirmation.replaceAll(':id', order.id),
                                      );
                                    } else if (context.mounted) {
                                      final err = ref.read(checkoutNotifierProvider).error ?? 'Order could not be placed. Please check details and try again.';
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(err),
                                          backgroundColor: AppColors.error,
                                        ),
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
                                    _selectedPaymentMethod == 'COD' ? context.tr('PLACE ORDER (COD)') : context.tr('CONTINUE & PAY'),
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => AppErrorView(message: AppErrorView.friendlyMessage(err)),
      ),
    );
  }

  Widget _buildStepItem({
    required String number,
    required String title,
    required bool isActive,
    required bool isDone,
  }) {
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: isDone
                ? Colors.green
                : isActive
                    ? AppColors.primary
                    : Colors.grey.shade400,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check, size: 14, color: Colors.white)
                : Text(
                    number,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? Colors.black87 : Colors.grey.shade500,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentTile({
    required String value,
    required IconData icon,
    required String title,
    required String subtitle,
    String? badgeText,
    Color? badgeColor,
  }) {
    final isSelected = _selectedPaymentMethod == value;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary.withAlpha(10) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? AppColors.primary : Colors.grey.shade200,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: RadioListTile<String>(
        value: value,
        groupValue: _selectedPaymentMethod,
        activeColor: AppColors.primary,
        onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        secondary: Icon(icon, color: isSelected ? AppColors.primary : Colors.grey.shade700),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            if (badgeText != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: (badgeColor ?? Colors.blue).withAlpha(25),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badgeColor ?? Colors.blue,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ),
    );
  }
}
