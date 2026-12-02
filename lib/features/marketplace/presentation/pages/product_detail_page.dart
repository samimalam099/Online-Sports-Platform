import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/services/location_service.dart';
import '../../domain/entities/marketplace_enums.dart';
import '../../domain/entities/product_variant.dart';
import '../../domain/entities/shipping_address.dart';
import '../providers/marketplace_providers.dart';
import '../widgets/quantity_stepper_widget.dart';
import '../widgets/variant_selector_widget.dart';

import '../../../../core/localization/app_localizations.dart';
class ProductDetailPage extends ConsumerStatefulWidget {
  final String productId;

  const ProductDetailPage({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  ProductVariant? _selectedVariant;
  int _quantity = 1;
  int _selectedImageIndex = 0;

  ShippingAddress? _deliveryAddress;
  List<ShippingAddress> _savedAddresses = [];

  @override
  void initState() {
    super.initState();
    _loadDeliveryAddress();
  }

  Future<void> _loadDeliveryAddress() async {
    try {
      final remoteDs = ref.read(marketplaceRemoteDataSourceProvider);
      final addrs = await remoteDs.getAddresses('current_user');
      if (mounted) {
        setState(() {
          _savedAddresses = addrs;
          if (addrs.isNotEmpty) {
            _deliveryAddress = addrs.firstWhere((a) => a.isDefault, orElse: () => addrs.first);
            ref.read(checkoutNotifierProvider.notifier).selectAddress(_deliveryAddress!);
          }
        });
      }
    } catch (_) {
    }
  }

  void _showAddressSelectionModal(BuildContext context) {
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
                        ctx.tr('Select Delivery Location'),
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(),

                  // Option 1: Use Current Location (GPS)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.withAlpha(20),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.my_location_rounded, color: Colors.green),
                    ),
                    title: Text(
                      ctx.tr('Use current location'),
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                    subtitle: Text(ctx.tr('Auto-detect your location using GPS'), style: TextStyle(fontSize: 11)),
                    onTap: () async {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(ctx.tr('Detecting your GPS location...')), duration: Duration(seconds: 1)),
                      );
                      try {
                        final loc = await AppLocationServiceImpl().getCurrentLocation();
                        if (context.mounted) {
                          _showAddressFormModal(
                            context,
                            prefilledCity: loc.city,
                            prefilledState: loc.state,
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          _showAddressFormModal(context);
                        }
                      }
                    },
                  ),
                  const Divider(),

                  // Option 2: Add New Address Manually
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(20),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add_location_alt_outlined, color: AppColors.primary),
                    ),
                    title: Text(
                      ctx.tr('Add a new address'),
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _showAddressFormModal(context);
                    },
                  ),
                  const Divider(),

                  Text(
                    ctx.tr('Saved Addresses'),
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),

                  if (_savedAddresses.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text(ctx.tr('No addresses saved yet. Tap "Add a new address" above.'))),
                    )
                  else
                    Expanded(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _savedAddresses.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (ctx, i) {
                          final addr = _savedAddresses[i];
                          final isSelected = _deliveryAddress?.id == addr.id;

                          return InkWell(
                            onTap: () {
                              setState(() {
                                _deliveryAddress = addr;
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
                                    groupValue: _deliveryAddress?.id,
                                    activeColor: AppColors.primary,
                                    onChanged: (val) {
                                      setState(() {
                                        _deliveryAddress = addr;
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
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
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
                                          style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          ctx.tr('Phone: {phone}', {'phone': '${addr.phone}'}),
                                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                        ),
                                        if (isSelected) ...[
                                          const SizedBox(height: 8),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.primary,
                                              foregroundColor: Colors.white,
                                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                              minimumSize: Size.zero,
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            ),
                                            onPressed: () async {
                                              setState(() => _deliveryAddress = addr);
                                              ref.read(checkoutNotifierProvider.notifier).selectAddress(addr);
                                              await ref.read(cartNotifierProvider.notifier).addToCart(
                                                    productId: widget.productId,
                                                    variantId: _selectedVariant?.id,
                                                    quantity: _quantity,
                                                  );
                                              if (ctx.mounted) Navigator.pop(ctx);
                                              if (context.mounted) {
                                                context.push(AppRoutes.checkout);
                                              }
                                            },
                                            child: Text(ctx.tr('Deliver here')),
                                          ),
                                        ],
                                      ],
                                    ),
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

  void _showAddressFormModal(
    BuildContext context, {
    ShippingAddress? editAddress,
    String? prefilledCity,
    String? prefilledState,
    String? prefilledPin,
  }) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: editAddress?.name ?? '');
    final phoneCtrl = TextEditingController(text: editAddress?.phone ?? '');
    final pinCtrl = TextEditingController(text: editAddress?.postalCode ?? prefilledPin ?? '');
    final addr1Ctrl = TextEditingController(text: editAddress?.addressLine1 ?? '');
    final addr2Ctrl = TextEditingController(text: editAddress?.addressLine2 ?? '');
    final landmarkCtrl = TextEditingController(text: editAddress?.landmark ?? '');
    final cityCtrl = TextEditingController(text: editAddress?.city ?? prefilledCity ?? '');
    final stateCtrl = TextEditingController(text: editAddress?.state ?? prefilledState ?? '');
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
                            editAddress == null ? ctx.tr('Set Delivery Address') : ctx.tr('Edit Delivery Address'),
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
                          hintText: ctx.tr('Enter recipient name'),
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter recipient name' : null,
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
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter house/building' : null,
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
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter area/colony' : null,
                      ),
                      const SizedBox(height: 12),

                      // Landmark (Optional)
                      TextFormField(
                        controller: landmarkCtrl,
                        decoration: InputDecoration(
                          labelText: ctx.tr('Landmark (Optional for delivery driver)'),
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
                                        _deliveryAddress = saved;
                                      });
                                      ref.read(checkoutNotifierProvider.notifier).selectAddress(saved);

                                      // Add this product to cart for checkout & payment
                                      await ref.read(cartNotifierProvider.notifier).addToCart(
                                            productId: widget.productId,
                                            variantId: _selectedVariant?.id,
                                            quantity: _quantity,
                                          );

                                      navigator.pop();
                                      messenger.showSnackBar(
                                        SnackBar(
                                          content: Text(ctx.tr('Address saved! Proceeding to Payment...')),
                                          backgroundColor: Colors.green,
                                          duration: Duration(seconds: 2),
                                        ),
                                      );

                                      if (context.mounted) {
                                        context.push(AppRoutes.checkout);
                                      }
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

  void _showAddReviewDialog(BuildContext context, String productId) {
    int rating = 5;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(context.tr('Write a Review')),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('Your Rating:')),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final starNum = index + 1;
                        return IconButton(
                          icon: Icon(
                            starNum <= rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: Colors.amber,
                            size: 32,
                          ),
                          onPressed: () {
                            setDialogState(() => rating = starNum);
                          },
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: commentController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: context.tr('Your Experience'),
                        hintText: context.tr('Share feedback about the quality and performance...'),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(context.tr('Cancel')),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await ref
                        .read(productReviewRepositoryProvider)
                        .addProductReview(
                          productId: productId,
                          userId: 'current_user',
                          userName: 'You',
                          rating: rating.toDouble(),
                          comment: commentController.text.trim(),
                        );
                    ref.invalidate(productReviewsProvider(productId));
                    ref.invalidate(productDetailsProvider(productId));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(context.tr('Review posted successfully!'))),
                      );
                    }
                  },
                  child: Text(context.tr('Submit Review')),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailsProvider(widget.productId));
    final wishlistAsync = ref.watch(wishlistNotifierProvider);

    final isWishlisted = wishlistAsync.when(
      data: (items) => items.any((i) => i.productId == widget.productId),
      loading: () => false,
      error: (_, __) => false,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Product Details')),
        actions: [
          IconButton(
            icon: Icon(
              isWishlisted
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isWishlisted ? AppColors.error : null,
            ),
            onPressed: () {
              ref
                  .read(wishlistNotifierProvider.notifier)
                  .toggleWishlist(widget.productId);
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => context.push(AppRoutes.cart),
          ),
        ],
      ),
      body: productAsync.when(
        data: (product) {
          if (product == null) {
            return Center(child: Text(context.tr('Product not found.')));
          }

          final sellerAsync = ref.watch(sellerProvider(product.sellerId));
          final reviewsAsync = ref.watch(productReviewsProvider(product.id));

          if (product.variants.isNotEmpty && _selectedVariant == null) {
            _selectedVariant = product.variants.first;
          }

          final activePrice = _selectedVariant != null
              ? _selectedVariant!.priceInRupees
              : product.priceInRupees;

          final comparePrice = _selectedVariant != null
              ? _selectedVariant!.compareAtPriceInRupees
              : product.compareAtPriceInRupees;

          final currentImageUrl = product.images.isNotEmpty
              ? product.images[_selectedImageIndex.clamp(0, product.images.length - 1)].url
              : product.primaryImageUrl;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: AppSpacing.insetAllLg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Image Viewer
                      Container(
                        height: 260,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(15),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            currentImageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Center(
                              child: Icon(
                                Icons.sports_baseball_rounded,
                                size: 96,
                                color: AppColors.primary.withAlpha(120),
                              ),
                            ),
                            loadingBuilder: (_, child, progress) {
                              if (progress == null) return child;
                              return const Center(child: CircularProgressIndicator());
                            },
                          ),
                        ),
                      ),
                      AppSpacing.gapSm,

                      // Thumbnail Carousel
                      if (product.images.length > 1) ...[
                        SizedBox(
                          height: 60,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: product.images.length,
                            itemBuilder: (context, idx) {
                              final img = product.images[idx];
                              final isSelected = idx == _selectedImageIndex;
                              return GestureDetector(
                                onTap: () => setState(() => _selectedImageIndex = idx),
                                child: Container(
                                  width: 60,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSelected ? AppColors.primary : Colors.grey.shade300,
                                      width: isSelected ? 2 : 1,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Image.network(
                                      img.url,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.image, size: 24),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        AppSpacing.gapMd,
                      ],

                      // Brand & Title
                      Text(
                        product.brand.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(product.name, style: AppTypography.h2),
                      AppSpacing.gapSm,

                      // Rating & Reviews & Stock Status
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade700,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star_rounded, color: Colors.white, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  '${product.rating}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            context.tr('({reviewCount} Ratings)', {'reviewCount': '${product.reviewCount}'}),
                            style: AppTypography.caption,
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: product.stockStatus == StockStatus.inStock
                                  ? Colors.green.withAlpha(25)
                                  : AppColors.error.withAlpha(25),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              product.stockStatus == StockStatus.inStock ? context.tr('In Stock') : context.tr('Out of Stock'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: product.stockStatus == StockStatus.inStock
                                    ? Colors.green.shade800
                                    : AppColors.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.gapMd,

                      // Price Section
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '₹${activePrice.toStringAsFixed(0)}',
                            style: AppTypography.h1.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (comparePrice != null) ...[
                            AppSpacing.gapSm,
                            Text(
                              '₹${comparePrice.toStringAsFixed(0)}',
                              style: AppTypography.bodyMedium.copyWith(
                                decoration: TextDecoration.lineThrough,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                          if (product.discountPercentage != null) ...[
                            AppSpacing.gapSm,
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.red.shade600,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                context.tr('{discountPercentage}% OFF', {'discountPercentage': '${product.discountPercentage}'}),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        context.tr('Inclusive of all taxes. Free shipping on orders above ₹999.'),
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      AppSpacing.gapLg,

                      // Variant Selector & Quantity Stepper
                      if (product.hasVariants) ...[
                        VariantSelectorWidget(
                          variants: product.variants,
                          selectedVariant: _selectedVariant,
                          onVariantSelected: (v) {
                            setState(() {
                              _selectedVariant = v;
                            });
                          },
                        ),
                        AppSpacing.gapMd,
                      ],

                      // Quantity Selector
                      Row(
                        children: [
                          Text(context.tr('Quantity:'), style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(width: 16),
                          QuantityStepperWidget(
                            quantity: _quantity,
                            onChanged: (newQty) {
                              setState(() => _quantity = newQty);
                            },
                          ),
                        ],
                      ),
                      AppSpacing.gapLg,

                      // Delivery Address & Location Box (Flipkart Style)
                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                        elevation: 0,
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 22),
                                      const SizedBox(width: 8),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            context.tr('Deliver to:'),
                                            style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold),
                                          ),
                                          Text(
                                            _deliveryAddress != null
                                                ? '${_deliveryAddress!.name} - ${_deliveryAddress!.postalCode}'
                                                : context.tr('Set Delivery Location'),
                                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.primary,
                                      side: const BorderSide(color: AppColors.primary),
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                    ),
                                    onPressed: () => _showAddressSelectionModal(context),
                                    child: Text(_deliveryAddress != null ? context.tr('CHANGE') : context.tr('SELECT / ADD')),
                                  ),
                                ],
                              ),
                              if (_deliveryAddress != null) ...[
                                const Divider(height: 16),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withAlpha(20),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        _deliveryAddress!.addressType.toUpperCase(),
                                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _deliveryAddress!.formattedAddress,
                                            style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            context.tr('Contact: {phone}', {'phone': '${_deliveryAddress!.phone}'}),
                                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ] else ...[
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () => _showAddressSelectionModal(context),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withAlpha(15),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: Colors.orange.withAlpha(40)),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.add_location_alt_outlined, color: Colors.orange, size: 18),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            context.tr('Tap here to add delivery address & GPS location for the delivery person.'),
                                            style: TextStyle(fontSize: 11, color: Colors.black87, fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const Icon(Icons.bolt_rounded, color: Colors.green, size: 18),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      context.tr('Fast delivery in 3-4 days • Free delivery above ₹999 • Cash on Delivery available'),
                                      style: TextStyle(fontSize: 11, color: Colors.green.shade800, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      AppSpacing.gapLg,

                      // Trust Badges
                      Row(
                        children: [
                          Expanded(
                            child: _buildTrustBadge(
                              icon: Icons.assignment_return_outlined,
                              title: context.tr('7 Days Return'),
                              subtitle: context.tr('Easy replacements'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTrustBadge(
                              icon: Icons.verified_user_outlined,
                              title: context.tr('100% Genuine'),
                              subtitle: context.tr('Direct from brand'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTrustBadge(
                              icon: Icons.security_outlined,
                              title: context.tr('Warranty'),
                              subtitle: context.tr('Brand supported'),
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.gapLg,

                      // Description
                      Text(context.tr('Product Description'), style: AppTypography.h3),
                      AppSpacing.gapSm,
                      Text(product.description, style: AppTypography.bodyMedium),
                      AppSpacing.gapLg,

                      // Specifications Table
                      if (product.specifications.isNotEmpty) ...[
                        Text(context.tr('Specifications & Details'), style: AppTypography.h3),
                        AppSpacing.gapSm,
                        Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            children: product.specifications.map((spec) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(color: Colors.grey.shade200),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        spec.key,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        spec.formattedValue,
                                        style: TextStyle(color: Colors.grey.shade800, fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        AppSpacing.gapLg,
                      ],

                      // Seller Card
                      sellerAsync.when(
                        data: (seller) {
                          if (seller == null) return const SizedBox();
                          return Card(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: AppColors.primary,
                                child: Icon(Icons.store_rounded, color: Colors.white),
                              ),
                              title: Text(seller.name, style: AppTypography.h3),
                              subtitle: Text(
                                context.tr('Rating: {rating} ★ ({reviewCount} orders)', {'rating': '${seller.rating}', 'reviewCount': '${seller.reviewCount}'}),
                                style: AppTypography.caption,
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () {
                                context.push(
                                  AppRoutes.sellerDetail.replaceAll(':id', seller.id),
                                );
                              },
                            ),
                          );
                        },
                        loading: () => const SizedBox(),
                        error: (_, __) => const SizedBox(),
                      ),
                      AppSpacing.gapLg,

                      // Reviews Summary Section with Add Review button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(context.tr('Customer Reviews'), style: AppTypography.h3),
                          TextButton.icon(
                            icon: const Icon(Icons.rate_review_outlined, size: 18),
                            label: Text(context.tr('Write Review')),
                            onPressed: () => _showAddReviewDialog(context, product.id),
                          ),
                        ],
                      ),
                      AppSpacing.gapSm,
                      reviewsAsync.when(
                        data: (reviews) {
                          if (reviews.isEmpty) {
                            return Text(context.tr('No reviews yet. Be the first to review this product!'));
                          }
                          return Column(
                            children: reviews.map((r) {
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: Padding(
                                  padding: AppSpacing.insetAllMd,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(r.userName, style: AppTypography.h3),
                                          Row(
                                            children: List.generate(
                                              5,
                                              (idx) => Icon(
                                                idx < r.rating.floor()
                                                    ? Icons.star_rounded
                                                    : Icons.star_outline_rounded,
                                                size: 16,
                                                color: Colors.amber,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (r.isVerifiedPurchase)
                                        Text(
                                          context.tr('Verified Purchase'),
                                          style: TextStyle(fontSize: 10, color: Colors.green),
                                        ),
                                      AppSpacing.gapXs,
                                      Text(r.comment, style: AppTypography.bodyMedium),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                        loading: () => const CircularProgressIndicator(),
                        error: (_, __) => const SizedBox(),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Sticky Add to Cart / Buy Now Bar
              Container(
                padding: AppSpacing.insetAllMd,
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(20),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.add_shopping_cart_rounded),
                        label: Text(context.tr('Add to Cart')),
                        onPressed: () {
                          ref.read(cartNotifierProvider.notifier).addToCart(
                                productId: product.id,
                                variantId: _selectedVariant?.id,
                                quantity: _quantity,
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.tr('Added {name} to Cart', {'name': '${product.name}'})),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                    ),
                    AppSpacing.gapMd,
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.flash_on_rounded),
                        label: Text(context.tr('Buy Now')),
                        onPressed: () async {
                          if (_deliveryAddress == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(context.tr('Please select or add your delivery address/location first.')),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                            _showAddressSelectionModal(context);
                            return;
                          }
                          ref.read(checkoutNotifierProvider.notifier).selectAddress(_deliveryAddress!);
                          await ref.read(cartNotifierProvider.notifier).addToCart(
                                productId: product.id,
                                variantId: _selectedVariant?.id,
                                quantity: _quantity,
                              );
                          if (context.mounted) {
                            context.push(AppRoutes.checkout);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
      ),
    );
  }

  Widget _buildTrustBadge({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
            textAlign: TextAlign.center,
          ),
          Text(
            subtitle,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 9),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
