import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../marketplace/presentation/providers/marketplace_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class AdminMarketplacePage extends ConsumerStatefulWidget {
  const AdminMarketplacePage({super.key});

  @override
  ConsumerState<AdminMarketplacePage> createState() => _AdminMarketplacePageState();
}

class _AdminMarketplacePageState extends ConsumerState<AdminMarketplacePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Products state
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  bool _isLoadingProducts = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _products = [];
  Map<String, dynamic> _stats = {
    'totalProducts': 0,
    'activeProducts': 0,
    'outOfStock': 0,
    'totalOrders': 0,
    'totalRevenue': 0,
  };

  final List<String> _categories = [
    'All',
    'Cricket',
    'Football',
    'Badminton',
    'Tennis',
    'Basketball',
    'Fitness',
    'Running',
    'Accessories',
  ];

  // Orders & Deliveries state
  final TextEditingController _orderSearchController = TextEditingController();
  String _selectedOrderStatus = 'ALL';
  bool _isLoadingOrders = false;
  List<Map<String, dynamic>> _orders = [];

  final List<String> _orderStatusFilters = [
    'ALL',
    'PENDING',
    'CONFIRMED',
    'SHIPPED',
    'OUT_FOR_DELIVERY',
    'DELIVERED',
    'CANCELLED',
  ];

  // Sellers state
  final TextEditingController _sellerSearchController = TextEditingController();
  String _selectedSellerStatus = 'ALL';
  bool _isLoadingSellers = false;
  List<Map<String, dynamic>> _sellers = [];

  final List<String> _sellerStatusFilters = [
    'ALL',
    'VERIFIED',
    'PENDING',
    'REJECTED',
    'SUSPENDED',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {});
      if (_tabController.index == 1 && _orders.isEmpty && !_isLoadingOrders) {
        _fetchOrders();
      } else if (_tabController.index == 2 && _sellers.isEmpty && !_isLoadingSellers) {
        _fetchSellers();
      }
    });
    _fetchProductsAndStats();
    _fetchOrders();
    _fetchSellers();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _orderSearchController.dispose();
    _sellerSearchController.dispose();
    super.dispose();
  }

  Future<void> _fetchSellers() async {
    setState(() {
      _isLoadingSellers = true;
    });

    try {
      final apiClient = ref.read(apiClientProvider);
      final query = <String, dynamic>{};
      if (_selectedSellerStatus != 'ALL') {
        query['status'] = _selectedSellerStatus;
      }
      if (_sellerSearchController.text.trim().isNotEmpty) {
        query['search'] = _sellerSearchController.text.trim();
      }

      final res = await apiClient.get('/admin/marketplace/sellers', queryParameters: query);

      List<Map<String, dynamic>> items = [];
      if (res is Map && res['data'] is List) {
        items = List<Map<String, dynamic>>.from(
          (res['data'] as List).whereType<Map>().map((m) => Map<String, dynamic>.from(m)),
        );
      } else if (res is List) {
        items = List<Map<String, dynamic>>.from(
          res.whereType<Map>().map((m) => Map<String, dynamic>.from(m)),
        );
      }

      setState(() {
        _sellers = items;
        _isLoadingSellers = false;
      });
    } catch (_) {
      setState(() {
        _isLoadingSellers = false;
      });
    }
  }

  Future<void> _updateSellerStatus(String sellerId, String newStatus) async {
    try {
      final apiClient = ref.read(apiClientProvider);
      await apiClient.patch(
        '/admin/marketplace/sellers/$sellerId/status',
        data: {'status': newStatus},
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Seller status updated to {newStatus}', {'newStatus': '$newStatus'})),
            backgroundColor: Colors.green,
          ),
        );
      }
      _fetchSellers();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Failed to update seller: {e}', {'e': '$e'})),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAddSellerModal(BuildContext context) {
    final businessNameController = TextEditingController();
    final ownerNameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final cityController = TextEditingController(text: 'Bengaluru');
    final commissionController = TextEditingController(text: '3.0');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(ctx.tr('Onboard New Sports Seller'),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: businessNameController,
                decoration: InputDecoration(
                  labelText: ctx.tr('Business / Brand Store Name *'),
                  hintText: ctx.tr('e.g. Cosco Sports Flagship'),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ownerNameController,
                decoration: InputDecoration(
                  labelText: ctx.tr('Owner / Contact Person *'),
                  hintText: ctx.tr('e.g. Amit Sharma'),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: phoneController,
                      decoration: InputDecoration(
                        labelText: ctx.tr('Phone *'),
                        hintText: '+91 98765 00000',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: ctx.tr('Email'),
                        hintText: ctx.tr('seller@brand.com'),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: cityController,
                      decoration: InputDecoration(
                        labelText: ctx.tr('Operating City'),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: commissionController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: ctx.tr('Platform Fee (%)'),
                        suffixText: '%',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    final bName = businessNameController.text.trim();
                    if (bName.isEmpty) return;

                    Navigator.pop(ctx);
                    try {
                      final apiClient = ref.read(apiClientProvider);
                      await apiClient.post(
                        '/admin/marketplace/sellers',
                        data: {
                          'businessName': bName,
                          'ownerName': ownerNameController.text.trim(),
                          'phone': phoneController.text.trim(),
                          'email': emailController.text.trim(),
                          'city': cityController.text.trim(),
                          'commissionRate': commissionController.text.trim(),
                          'status': 'VERIFIED',
                        },
                      );
                      _fetchSellers();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ctx.tr('Seller "{bName}" registered successfully.', {'bName': '$bName'})),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ctx.tr('Failed to onboard seller: {e}', {'e': '$e'})),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  child: Text(ctx.tr('Approve & Onboard Seller'),
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _fetchProductsAndStats() async {
    setState(() {
      _isLoadingProducts = true;
      _errorMessage = null;
    });

    try {
      final apiClient = ref.read(apiClientProvider);

      // Fetch Stats
      try {
        final statsRes = await apiClient.get('/admin/marketplace/stats');
        if (statsRes is Map && statsRes['data'] is Map) {
          _stats = Map<String, dynamic>.from(statsRes['data']);
        }
      } catch (_) {}

      // Fetch Products
      final query = <String, dynamic>{
        'limit': 100,
      };
      if (_selectedCategory != 'All') {
        query['category'] = _selectedCategory;
      }
      if (_searchController.text.trim().isNotEmpty) {
        query['search'] = _searchController.text.trim();
      }

      final res = await apiClient.get('/admin/marketplace/products', queryParameters: query);

      List<Map<String, dynamic>> items = [];
      if (res is Map && res['data'] is List) {
        items = List<Map<String, dynamic>>.from(
          (res['data'] as List).whereType<Map>().map((m) => Map<String, dynamic>.from(m)),
        );
      } else if (res is List) {
        items = List<Map<String, dynamic>>.from(
          res.whereType<Map>().map((m) => Map<String, dynamic>.from(m)),
        );
      }

      if (mounted) {
        setState(() {
          _products = items;
          _isLoadingProducts = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoadingProducts = false;
        });
      }
    }
  }

  Future<void> _fetchOrders() async {
    setState(() => _isLoadingOrders = true);

    try {
      final apiClient = ref.read(apiClientProvider);
      final query = <String, dynamic>{'limit': 50};
      if (_selectedOrderStatus != 'ALL') {
        query['status'] = _selectedOrderStatus;
      }
      if (_orderSearchController.text.trim().isNotEmpty) {
        query['search'] = _orderSearchController.text.trim();
      }

      final res = await apiClient.get('/admin/marketplace/orders', queryParameters: query);

      List<Map<String, dynamic>> items = [];
      if (res is Map && res['data'] is Map && res['data']['data'] is List) {
        items = List<Map<String, dynamic>>.from(
          (res['data']['data'] as List).whereType<Map>().map((m) => Map<String, dynamic>.from(m)),
        );
      } else if (res is Map && res['data'] is List) {
        items = List<Map<String, dynamic>>.from(
          (res['data'] as List).whereType<Map>().map((m) => Map<String, dynamic>.from(m)),
        );
      }

      if (mounted) {
        setState(() {
          _orders = items;
          _isLoadingOrders = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingOrders = false);
    }
  }

  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    try {
      final apiClient = ref.read(apiClientProvider);
      await apiClient.patch(
        '/admin/marketplace/orders/$orderId/status',
        data: {'status': newStatus},
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Order status updated to {newStatus}', {'newStatus': '$newStatus'})),
            backgroundColor: Colors.green,
          ),
        );
      }
      _fetchOrders();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Failed to update status: {e}', {'e': '$e'})),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _openGoogleMaps(String address) async {
    final query = Uri.encodeComponent(address);
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Could not open Google Maps'))),
        );
      }
    }
  }

  Future<void> _callCustomer(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final url = Uri.parse('tel:$cleanPhone');
    try {
      await launchUrl(url);
    } catch (_) {}
  }

  Future<void> _deleteProduct(String productId, String productName) async {
    if (productId.isEmpty || productId == 'undefined' || productId == 'null') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Cannot delete: Missing or invalid product ID.')),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.tr('Delete Product')),
        content: Text(ctx.tr('Are you sure you want to permanently delete "{productName}"? This will remove it from the online store.', {'productName': '$productName'})),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.tr('Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.tr('Delete')),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final apiClient = ref.read(apiClientProvider);
      await apiClient.delete('/admin/marketplace/products/$productId');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Product "{productName}" removed successfully!', {'productName': '$productName'})),
            backgroundColor: Colors.green,
          ),
        );
      }

      ref.invalidate(productListProvider);
      _fetchProductsAndStats();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Failed to delete product: {e}', {'e': '$e'})),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showAddProductModal(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final brandCtrl = TextEditingController(text: 'Playxera');
    final priceCtrl = TextEditingController();
    final origPriceCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: '20');
    final imageCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = 'Cricket';
    bool isSaving = false;

    final sampleImages = {
      'Cricket Bat': 'https://images.unsplash.com/photo-1593341646782-e0b495cff86d?w=800',
      'Match Football': 'https://images.unsplash.com/photo-1614632537190-23e4146777db?w=800',
      'Badminton Racket': 'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?w=800',
      'Tennis Balls': 'https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?w=800',
      'Gym Dumbbells': 'https://images.unsplash.com/photo-1584735935682-2f2b69dff9d2?w=800',
      'Basketball': 'https://images.unsplash.com/photo-1519766304817-4f37bda74a29?w=800',
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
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
                            ctx.tr('Add Marketplace Product'),
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const Divider(),
                      const SizedBox(height: 8),

                      // Name
                      TextFormField(
                        controller: nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: ctx.tr('Product Name *'),
                          hintText: ctx.tr('e.g. SG Savage Edition English Willow Cricket Bat'),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter product name' : null,
                      ),
                      const SizedBox(height: 12),

                      // Category & Brand
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: category,
                              decoration: InputDecoration(
                                labelText: ctx.tr('Category *'),
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              items: _categories
                                  .where((c) => c != 'All')
                                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setModalState(() => category = val);
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: brandCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: InputDecoration(
                                labelText: ctx.tr('Brand *'),
                                hintText: ctx.tr('e.g. SG, Nike, Yonex'),
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter brand' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Price, MRP, Stock
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: priceCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration: InputDecoration(
                                labelText: ctx.tr('Price (₹) *'),
                                hintText: '1999',
                                prefixText: '₹',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter price' : null,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: origPriceCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration: InputDecoration(
                                labelText: ctx.tr('MRP / Original (₹)'),
                                hintText: '2999',
                                prefixText: '₹',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: stockCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration: InputDecoration(
                                labelText: ctx.tr('Stock *'),
                                hintText: '25',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Stock' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Image URL Field & Presets
                      TextFormField(
                        controller: imageCtrl,
                        decoration: InputDecoration(
                          labelText: ctx.tr('Product Image URL *'),
                          hintText: 'https://...',
                          prefixIcon: Icon(Icons.image_outlined),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (_) => setModalState(() {}),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Please provide image URL' : null,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: sampleImages.entries.map((entry) {
                          return ActionChip(
                            avatar: const Icon(Icons.photo_size_select_actual_outlined, size: 14),
                            label: Text(entry.key, style: const TextStyle(fontSize: 11)),
                            onPressed: () {
                              imageCtrl.text = entry.value;
                              setModalState(() {});
                            },
                          );
                        }).toList(),
                      ),
                      if (imageCtrl.text.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            height: 100,
                            width: double.infinity,
                            color: Colors.grey.shade100,
                            child: Image.network(
                              imageCtrl.text,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Center(
                                child: Text(ctx.tr('Invalid image link'), style: TextStyle(color: Colors.red, fontSize: 12)),
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),

                      // Description
                      TextFormField(
                        controller: descCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: ctx.tr('Product Description *'),
                          hintText: ctx.tr('Key features, materials, grade and warranty details...'),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter description' : null,
                      ),
                      const SizedBox(height: 16),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: isSaving
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  setModalState(() => isSaving = true);
                                  final messenger = ScaffoldMessenger.of(context);
                                  final navigator = Navigator.of(ctx);

                                  try {
                                    final apiClient = ref.read(apiClientProvider);
                                    final price = double.tryParse(priceCtrl.text.trim()) ?? 0.0;
                                    final originalPrice = double.tryParse(origPriceCtrl.text.trim()) ?? price;
                                    final stock = int.tryParse(stockCtrl.text.trim()) ?? 10;

                                    final payload = {
                                      'name': nameCtrl.text.trim(),
                                      'category': category,
                                      'brand': brandCtrl.text.trim(),
                                      'price': price,
                                      'originalPrice': originalPrice,
                                      'stock': stock,
                                      'imageUrl': imageCtrl.text.trim(),
                                      'images': [imageCtrl.text.trim()],
                                      'description': descCtrl.text.trim(),
                                      'warrantyMonths': 6,
                                      'returnWindowDays': 7,
                                      'isReturnable': true,
                                      'status': 'ACTIVE',
                                    };

                                    await apiClient.post('/admin/marketplace/products', data: payload);

                                    navigator.pop();
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(ctx.tr('Product published to marketplace successfully!')),
                                        backgroundColor: Colors.green,
                                      ),
                                    );

                                    ref.invalidate(productListProvider);
                                    _fetchProductsAndStats();
                                  } catch (e) {
                                    setModalState(() => isSaving = false);
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(ctx.tr('Failed to publish product: {e}', {'e': '$e'})),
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
                                  ctx.tr('PUBLISH PRODUCT'),
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(context.tr('Marketplace Admin & Deliveries')),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          indicatorColor: Colors.white,
          tabs: [
            Tab(
              icon: const Icon(Icons.inventory_2_outlined),
              text: context.tr('Products ({length})', {'length': '${_products.length}'}),
            ),
            Tab(
              icon: const Icon(Icons.local_shipping_outlined),
              text: context.tr('Orders & Deliveries ({length})', {'length': '${_orders.length}'}),
            ),
            Tab(
              icon: const Icon(Icons.verified_user_outlined),
              text: context.tr('Sellers ({length})', {'length': '${_sellers.length}'}),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.tr('Refresh'),
            onPressed: () {
              if (_tabController.index == 0) {
                _fetchProductsAndStats();
              } else if (_tabController.index == 1) {
                _fetchOrders();
              } else {
                _fetchSellers();
              }
            },
          ),
        ],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_shopping_cart_rounded),
              label: Text(context.tr('Add Product'), style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () => _showAddProductModal(context),
            )
          : _tabController.index == 2
              ? FloatingActionButton.extended(
                  backgroundColor: Colors.teal.shade700,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: Text(context.tr('Onboard Seller'), style: TextStyle(fontWeight: FontWeight.bold)),
                  onPressed: () => _showAddSellerModal(context),
                )
              : null,
      body: TabBarView(
        controller: _tabController,
        children: [
          // ============================================
          // TAB 1: PRODUCT MANAGEMENT
          // ============================================
          Column(
            children: [
              // 1. Stats Overview Bar
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    _buildStatCard(
                      title: context.tr('Total Products'),
                      value: '${_stats['totalProducts'] ?? _products.length}',
                      icon: Icons.inventory_2_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    _buildStatCard(
                      title: context.tr('Active Listed'),
                      value: '${_stats['activeProducts'] ?? _products.where((p) => p['status'] == 'ACTIVE').length}',
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 8),
                    _buildStatCard(
                      title: context.tr('Out of Stock'),
                      value: '${_stats['outOfStock'] ?? _products.where((p) => (p['stock'] ?? 0) <= 0).length}',
                      icon: Icons.warning_amber_rounded,
                      color: Colors.red,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // 2. Search & Category Filters
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: context.tr('Search products by name, brand or SKU...'),
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  _fetchProductsAndStats();
                                },
                              )
                            : null,
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onSubmitted: (_) => _fetchProductsAndStats(),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _categories.map((cat) {
                          final isSelected = _selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              label: Text(cat),
                              selected: isSelected,
                              selectedColor: AppColors.primary.withAlpha(30),
                              checkmarkColor: AppColors.primary,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? AppColors.primary : Colors.black87,
                              ),
                              onSelected: (val) {
                                setState(() => _selectedCategory = cat);
                                _fetchProductsAndStats();
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // 3. Product List Body
              Expanded(
                child: _isLoadingProducts
                    ? const Center(child: CircularProgressIndicator())
                    : _errorMessage != null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                                const SizedBox(height: 8),
                                Text(_errorMessage!, style: const TextStyle(color: AppColors.error)),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: _fetchProductsAndStats,
                                  child: Text(context.tr('Retry')),
                                ),
                              ],
                            ),
                          )
                        : _products.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.inventory_outlined, size: 64, color: Colors.grey.shade400),
                                    const SizedBox(height: 12),
                                    Text(context.tr('No products found'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 8),
                                    ElevatedButton.icon(
                                      icon: const Icon(Icons.add),
                                      label: Text(context.tr('Add First Product')),
                                      onPressed: () => _showAddProductModal(context),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(14, 12, 14, 80),
                                itemCount: _products.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 10),
                                itemBuilder: (ctx, i) {
                                  final p = _products[i];
                                  final pId = (p['id'] ?? '').toString();
                                  final name = (p['name'] ?? 'Unnamed Product').toString();
                                  final brand = (p['brand'] ?? 'Playxera').toString();
                                  final category = (p['category'] ?? 'Sports').toString();
                                  final price = (p['price'] as num?)?.toDouble() ?? 0.0;
                                  final originalPrice = (p['originalPrice'] as num?)?.toDouble();
                                  final stock = (p['stock'] as num?)?.toInt() ?? 0;
                                  final imageUrl = (p['imageUrl'] ?? '').toString();

                                  return Card(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      side: BorderSide(color: Colors.grey.shade200),
                                    ),
                                    elevation: 0.5,
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: Container(
                                              width: 72,
                                              height: 72,
                                              color: Colors.grey.shade100,
                                              child: imageUrl.isNotEmpty
                                                  ? Image.network(
                                                      imageUrl,
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (_, __, ___) => const Icon(
                                                        Icons.sports_baseball_rounded,
                                                        color: AppColors.primary,
                                                        size: 32,
                                                      ),
                                                    )
                                                  : const Icon(
                                                      Icons.sports_baseball_rounded,
                                                      color: AppColors.primary,
                                                      size: 32,
                                                    ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: AppColors.primary.withAlpha(20),
                                                        borderRadius: BorderRadius.circular(4),
                                                      ),
                                                      child: Text(
                                                        category.toUpperCase(),
                                                        style: const TextStyle(
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.bold,
                                                          color: AppColors.primary,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      brand,
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w600,
                                                        color: Colors.grey.shade700,
                                                      ),
                                                    ),
                                                    const Spacer(),
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: stock > 0 ? Colors.green.withAlpha(20) : Colors.red.withAlpha(20),
                                                        borderRadius: BorderRadius.circular(4),
                                                      ),
                                                      child: Text(
                                                        stock > 0 ? ctx.tr('Stock: {stock}', {'stock': '$stock'}) : ctx.tr('Out of Stock'),
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.bold,
                                                          color: stock > 0 ? Colors.green.shade800 : Colors.red.shade800,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  name,
                                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 6),
                                                Row(
                                                  children: [
                                                    Text(
                                                      '₹${price.toStringAsFixed(0)}',
                                                      style: const TextStyle(
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 15,
                                                        color: Colors.black,
                                                      ),
                                                    ),
                                                    if (originalPrice != null && originalPrice > price) ...[
                                                      const SizedBox(width: 6),
                                                      Text(
                                                        '₹${originalPrice.toStringAsFixed(0)}',
                                                        style: TextStyle(
                                                          decoration: TextDecoration.lineThrough,
                                                          color: Colors.grey.shade500,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                    const Spacer(),
                                                    IconButton(
                                                      icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 22),
                                                      tooltip: ctx.tr('Delete Product'),
                                                      onPressed: (pId.isEmpty || pId == 'undefined')
                                                          ? null
                                                          : () => _deleteProduct(pId, name),
                                                    ),
                                                  ],
                                                ),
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

          // ============================================
          // TAB 2: ORDERS & DELIVERY LOCATIONS (FOR DEALERS)
          // ============================================
          Column(
            children: [
              // Search & Status filters for orders
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _orderSearchController,
                      decoration: InputDecoration(
                        hintText: context.tr('Search orders by Order #, Customer, or City...'),
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _orderSearchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _orderSearchController.clear();
                                  _fetchOrders();
                                },
                              )
                            : null,
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onSubmitted: (_) => _fetchOrders(),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _orderStatusFilters.map((st) {
                          final isSelected = _selectedOrderStatus == st;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              label: Text(st),
                              selected: isSelected,
                              selectedColor: AppColors.primary.withAlpha(30),
                              checkmarkColor: AppColors.primary,
                              labelStyle: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? AppColors.primary : Colors.black87,
                              ),
                              onSelected: (val) {
                                setState(() => _selectedOrderStatus = st);
                                _fetchOrders();
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Orders List
              Expanded(
                child: _isLoadingOrders
                    ? const Center(child: CircularProgressIndicator())
                    : _orders.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.local_shipping_outlined, size: 64, color: Colors.grey.shade400),
                                const SizedBox(height: 12),
                                Text(context.tr('No orders found'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: _fetchOrders,
                                  child: Text(context.tr('Refresh Orders')),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(12),
                            itemCount: _orders.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 14),
                            itemBuilder: (ctx, i) {
                              final o = _orders[i];
                              final oId = (o['id'] ?? '').toString();
                              final orderNumber = (o['orderNumber'] ?? 'PLX-ORD').toString();
                              final status = (o['status'] ?? 'PENDING').toString().toUpperCase();
                              final paymentMethod = (o['paymentMethod'] ?? 'COD').toString().toUpperCase();
                              final paymentStatus = (o['paymentStatus'] ?? 'PENDING').toString().toUpperCase();
                              final totalAmount = (o['totalAmount'] as num?)?.toDouble() ?? 0.0;
                              final createdAt = DateTime.tryParse(o['createdAt']?.toString() ?? '') ?? DateTime.now();

                              // Address map
                              final addr = o['shippingAddress'] is Map ? Map<String, dynamic>.from(o['shippingAddress']) : <String, dynamic>{};
                              final customerName = (addr['name'] ?? o['user']?['name'] ?? 'Customer').toString();
                              final customerPhone = (addr['phone'] ?? o['user']?['mobile'] ?? '').toString();
                              final addressLine1 = (addr['addressLine1'] ?? 'Street Address').toString();
                              final addressLine2 = addr['addressLine2']?.toString();
                              final landmark = addr['landmark']?.toString();
                              final city = (addr['city'] ?? '').toString();
                              final state = (addr['state'] ?? '').toString();
                              final postalCode = (addr['postalCode'] ?? '').toString();
                              final addressType = (addr['addressType'] ?? 'HOME').toString();

                              final fullAddressString = [
                                addressLine1,
                                if (addressLine2 != null && addressLine2.isNotEmpty) addressLine2,
                                if (landmark != null && landmark.isNotEmpty) 'Near $landmark',
                                if (city.isNotEmpty) city,
                                if (state.isNotEmpty) state,
                                if (postalCode.isNotEmpty) postalCode,
                                'India',
                              ].join(', ');

                              final items = o['items'] is List ? (o['items'] as List).whereType<Map>().toList() : [];

                              return Card(
                                elevation: 1,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(color: Colors.grey.shade300),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // 1. Order Header: Number & Status Badge
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                orderNumber,
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                              ),
                                              Text(
                                                '${createdAt.day}/${createdAt.month}/${createdAt.year} at ${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}',
                                                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                              ),
                                            ],
                                          ),
                                          _buildOrderStatusChip(status),
                                        ],
                                      ),
                                      const Divider(height: 20),

                                      // 2. Customer Contact Info
                                      Row(
                                        children: [
                                          const Icon(Icons.person_outline, size: 18, color: Colors.black87),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              customerName,
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                            ),
                                          ),
                                          if (customerPhone.isNotEmpty)
                                            OutlinedButton.icon(
                                              icon: const Icon(Icons.phone, size: 15, color: Colors.green),
                                              label: Text(customerPhone, style: const TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold)),
                                              style: OutlinedButton.styleFrom(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                minimumSize: Size.zero,
                                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                side: const BorderSide(color: Colors.green),
                                              ),
                                              onPressed: () => _callCustomer(customerPhone),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),

                                      // 3. DELIVERY LOCATION BOX (PROMINENT FOR DEALER)
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.green.withAlpha(12),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: Colors.green.withAlpha(50)),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(Icons.delivery_dining_rounded, color: Colors.green, size: 20),
                                                const SizedBox(width: 6),
                                                Text(
                                                  ctx.tr('DELIVERY DESTINATION LOCATION'),
                                                  style: TextStyle(
                                                    color: Colors.green,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 11,
                                                    letterSpacing: 0.5,
                                                  ),
                                                ),
                                                const Spacer(),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius: BorderRadius.circular(4),
                                                    border: Border.all(color: Colors.green.shade300),
                                                  ),
                                                  child: Text(
                                                    addressType.toUpperCase(),
                                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green.shade800),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              fullAddressString,
                                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, height: 1.3),
                                            ),
                                            if (landmark != null && landmark.isNotEmpty) ...[
                                              const SizedBox(height: 6),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: Colors.amber.withAlpha(30),
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    const Icon(Icons.flag_rounded, size: 14, color: Colors.amber),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      ctx.tr('Landmark: {landmark}', {'landmark': '$landmark'}),
                                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.brown.shade800),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                            const SizedBox(height: 10),
                                            // Navigation Button
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton.icon(
                                                icon: const Icon(Icons.directions_rounded, size: 18),
                                                label: Text(ctx.tr('Open in Google Maps (Navigation)')),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: Colors.green.shade700,
                                                  foregroundColor: Colors.white,
                                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                                ),
                                                onPressed: () => _openGoogleMaps(fullAddressString),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 10),

                                      // 4. Payment Mode Banner
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: paymentMethod == 'COD' ? Colors.orange.withAlpha(20) : Colors.blue.withAlpha(20),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              paymentMethod == 'COD' ? Icons.payments_rounded : Icons.check_circle_rounded,
                                              color: paymentMethod == 'COD' ? Colors.orange.shade800 : Colors.blue.shade800,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                paymentMethod == 'COD'
                                                    ? ctx.tr('CASH ON DELIVERY: Collect ₹{toStringAsFixed} at doorstep', {'toStringAsFixed': '${totalAmount.toStringAsFixed(0)}'})
                                                    : ctx.tr('ONLINE PAYMENT ({paymentStatus}): ₹{toStringAsFixed} (Already Paid)', {'paymentStatus': '$paymentStatus', 'toStringAsFixed': '${totalAmount.toStringAsFixed(0)}'}),
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: paymentMethod == 'COD' ? Colors.orange.shade900 : Colors.blue.shade900,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),

                                      // 5. Ordered Items List
                                      ...items.map((item) {
                                        final prodName = (item['productName'] ?? item['product']?['name'] ?? 'Product').toString();
                                        final qty = item['quantity'] ?? 1;
                                        final price = (item['unitPrice'] ?? item['price'] ?? 0);
                                        final img = (item['productImage'] ?? item['product']?['imageUrl'] ?? '').toString();

                                        return Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 4),
                                          child: Row(
                                            children: [
                                              ClipRRect(
                                                borderRadius: BorderRadius.circular(4),
                                                child: Container(
                                                  width: 36,
                                                  height: 36,
                                                  color: Colors.grey.shade100,
                                                  child: img.isNotEmpty
                                                      ? Image.network(img, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.sports, size: 18))
                                                      : const Icon(Icons.sports, size: 18),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  prodName,
                                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Text(
                                                ctx.tr('Qty: {qty} • ₹{price}', {'qty': '$qty', 'price': '$price'}),
                                                style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                      const Divider(height: 16),

                                      // 6. Action: Update Order Status
                                      Row(
                                        children: [
                                          Text(
                                            ctx.tr('Update Delivery Status:'),
                                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey),
                                          ),
                                          const Spacer(),
                                          PopupMenuButton<String>(
                                            onSelected: (newSt) => _updateOrderStatus(oId, newSt),
                                            itemBuilder: (c) => [
                                              PopupMenuItem(value: 'CONFIRMED', child: Text(c.tr('Confirm Order'))),
                                              PopupMenuItem(value: 'PACKED', child: Text(c.tr('Mark Packed'))),
                                              PopupMenuItem(value: 'SHIPPED', child: Text(c.tr('Out for Delivery'))),
                                              PopupMenuItem(value: 'DELIVERED', child: Text(c.tr('Mark Delivered (Delivered)'))),
                                              PopupMenuItem(value: 'CANCELLED', child: Text(c.tr('Cancel Order'))),
                                            ],
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Row(
                                                children: [
                                                  Text(ctx.tr('Change Status'), style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                                  SizedBox(width: 4),
                                                  Icon(Icons.arrow_drop_down, color: Colors.white, size: 16),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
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

          // ============================================
          // TAB 3: SELLERS & VERIFICATION MODERATION
          // ============================================
          Column(
            children: [
              // Search & Filter Bar
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      controller: _sellerSearchController,
                      decoration: InputDecoration(
                        hintText: context.tr('Search sellers by name, owner, city...'),
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: _sellerSearchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _sellerSearchController.clear();
                                  _fetchSellers();
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onSubmitted: (_) => _fetchSellers(),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _sellerStatusFilters.map((st) {
                          final isSel = _selectedSellerStatus == st;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6.0),
                            child: ChoiceChip(
                              label: Text(st, style: TextStyle(fontSize: 11, fontWeight: isSel ? FontWeight.bold : FontWeight.normal)),
                              selected: isSel,
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(color: isSel ? Colors.white : Colors.black87),
                              onSelected: (val) {
                                if (val) {
                                  setState(() => _selectedSellerStatus = st);
                                  _fetchSellers();
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Sellers List
              Expanded(
                child: _isLoadingSellers
                    ? const Center(child: CircularProgressIndicator())
                    : _sellers.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.storefront_outlined, size: 64, color: Colors.grey.shade400),
                                const SizedBox(height: 12),
                                Text(context.tr('No sellers found'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                                const SizedBox(height: 4),
                                Text(context.tr('Use "+ Onboard Seller" below to register a verified sports partner.'), style: TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: _sellers.length,
                            itemBuilder: (context, index) {
                              final seller = _sellers[index];
                              final sId = (seller['id'] ?? '').toString();
                              final sName = (seller['businessName'] ?? 'Seller').toString();
                              final sOwner = (seller['ownerName'] ?? '').toString();
                              final sCity = (seller['city'] ?? '').toString();
                              final sPhone = (seller['phone'] ?? '').toString();
                              final sEmail = (seller['email'] ?? '').toString();
                              final sStatus = (seller['status'] ?? 'VERIFIED').toString();
                              final pCount = (seller['productsCount'] ?? 0).toString();
                              final aCount = (seller['activeProductsCount'] ?? 0).toString();
                              final commission = (seller['commissionRate'] ?? 2.0).toString();
                              final rating = (seller['rating'] ?? 4.8).toString();

                              Color statusColor;
                              switch (sStatus) {
                                case 'VERIFIED':
                                  statusColor = Colors.green;
                                  break;
                                case 'PENDING':
                                  statusColor = Colors.orange;
                                  break;
                                case 'SUSPENDED':
                                  statusColor = Colors.purple;
                                  break;
                                case 'REJECTED':
                                default:
                                  statusColor = Colors.red;
                              }

                              return Card(
                                elevation: 1.5,
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Header: Name & Status Badge
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  sName,
                                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                                ),
                                                Text(
                                                  context.tr('Owner: {sOwner} • {sCity}', {'sOwner': '$sOwner', 'sCity': '$sCity'}),
                                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: statusColor.withAlpha(20),
                                              borderRadius: BorderRadius.circular(16),
                                              border: Border.all(color: statusColor.withAlpha(80)),
                                            ),
                                            child: Text(
                                              sStatus,
                                              style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),

                                      // Stats bar: Products, Rating, Fee
                                      Container(
                                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade50,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: Colors.grey.shade200),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                                          children: [
                                            Column(
                                              children: [
                                                Text(context.tr('Products'), style: TextStyle(fontSize: 10, color: Colors.grey)),
                                                Text('$aCount / $pCount', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                              ],
                                            ),
                                            Column(
                                              children: [
                                                Text(context.tr('Rating'), style: TextStyle(fontSize: 10, color: Colors.grey)),
                                                Row(
                                                  children: [
                                                    const Icon(Icons.star, size: 12, color: Colors.amber),
                                                    const SizedBox(width: 2),
                                                    Text(rating, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            Column(
                                              children: [
                                                Text(context.tr('Platform Fee'), style: TextStyle(fontSize: 10, color: Colors.grey)),
                                                Text('$commission%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 10),

                                      // Contact details
                                      Row(
                                        children: [
                                          Icon(Icons.phone_outlined, size: 14, color: Colors.grey.shade600),
                                          const SizedBox(width: 4),
                                          Text(sPhone, style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
                                          const SizedBox(width: 14),
                                          Icon(Icons.email_outlined, size: 14, color: Colors.grey.shade600),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              sEmail,
                                              style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Divider(height: 18),

                                      // Actions: Approve / Suspend / Reactivate
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          if (sStatus == 'PENDING') ...[
                                            OutlinedButton.icon(
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: Colors.red,
                                                side: const BorderSide(color: Colors.red),
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                              ),
                                              icon: const Icon(Icons.close, size: 14),
                                              label: Text(context.tr('Reject'), style: TextStyle(fontSize: 11)),
                                              onPressed: () => _updateSellerStatus(sId, 'REJECTED'),
                                            ),
                                            const SizedBox(width: 8),
                                            ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.green,
                                                foregroundColor: Colors.white,
                                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                              ),
                                              icon: const Icon(Icons.check, size: 14),
                                              label: Text(context.tr('Approve Seller'), style: TextStyle(fontSize: 11)),
                                              onPressed: () => _updateSellerStatus(sId, 'VERIFIED'),
                                            ),
                                          ],
                                          if (sStatus == 'VERIFIED') ...[
                                            OutlinedButton.icon(
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: Colors.orange.shade800,
                                                side: BorderSide(color: Colors.orange.shade800),
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                              ),
                                              icon: const Icon(Icons.pause_circle_outline, size: 14),
                                              label: Text(context.tr('Suspend Partner'), style: TextStyle(fontSize: 11)),
                                              onPressed: () => _updateSellerStatus(sId, 'SUSPENDED'),
                                            ),
                                          ],
                                          if (sStatus == 'SUSPENDED' || sStatus == 'REJECTED') ...[
                                            ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.blue.shade700,
                                                foregroundColor: Colors.white,
                                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                              ),
                                              icon: const Icon(Icons.replay_rounded, size: 14),
                                              label: Text(context.tr('Reactivate Seller'), style: TextStyle(fontSize: 11)),
                                              onPressed: () => _updateSellerStatus(sId, 'VERIFIED'),
                                            ),
                                          ],
                                        ],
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
        ],
      ),
    );
  }

  Widget _buildOrderStatusChip(String status) {
    Color bg;
    Color fg;

    switch (status) {
      case 'DELIVERED':
        bg = Colors.green.withAlpha(25);
        fg = Colors.green.shade800;
        break;
      case 'SHIPPED':
      case 'OUT_FOR_DELIVERY':
        bg = Colors.purple.withAlpha(25);
        fg = Colors.purple.shade800;
        break;
      case 'CONFIRMED':
      case 'PROCESSING':
      case 'PACKED':
        bg = Colors.blue.withAlpha(25);
        fg = Colors.blue.shade800;
        break;
      case 'CANCELLED':
        bg = Colors.red.withAlpha(25);
        fg = Colors.red.shade800;
        break;
      case 'PENDING':
      default:
        bg = Colors.orange.withAlpha(25);
        fg = Colors.orange.shade800;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(
        status,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: fg),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withAlpha(15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withAlpha(40)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
