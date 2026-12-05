import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/smart_search_bar.dart';
import '../../../sports/presentation/providers/recent_searches_provider.dart';

class UniversalSearchPage extends ConsumerStatefulWidget {
  final String? initialQuery;

  const UniversalSearchPage({super.key, this.initialQuery});

  @override
  ConsumerState<UniversalSearchPage> createState() =>
      _UniversalSearchPageState();
}

class _UniversalSearchPageState extends ConsumerState<UniversalSearchPage> {
  static const List<Map<String, String>> _categories = [
    {'key': 'all', 'label': 'All'},
    {'key': 'sports', 'label': 'Sports'},
    {'key': 'grounds', 'label': 'Grounds'},
    {'key': 'academies', 'label': 'Academies'},
    {'key': 'coaches', 'label': 'Coaches'},
    {'key': 'matches', 'label': 'Matches'},
    {'key': 'tournaments', 'label': 'Tournaments'},
    {'key': 'products', 'label': 'Products'},
  ];

  late final TextEditingController _queryController;
  final TextEditingController _cityController = TextEditingController();
  Timer? _debounce;

  String _selectedCategory = 'all';
  int _page = 1;
  bool _isLoading = false;
  String? _error;
  Map<String, List<Map<String, dynamic>>> _results = {};
  Map<String, int> _totals = {};

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(text: widget.initialQuery ?? '');
    if ((widget.initialQuery ?? '').trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _runSearch(resetPage: true));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _queryController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _runSearch(resetPage: true);
    });
  }

  Future<void> _runSearch({required bool resetPage}) async {
    final q = _queryController.text.trim();
    final city = _cityController.text.trim();
    if (q.isEmpty && city.isEmpty) {
      setState(() {
        _results = {};
        _totals = {};
        _error = null;
        _isLoading = false;
      });
      return;
    }

    if (resetPage) {
      _page = 1;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    if (q.isNotEmpty) {
      ref.read(recentSearchesProvider.notifier).addSearch(q);
    }

    try {
      final api = ref.read(apiClientProvider);
      final res = await api.get(
        ApiEndpoints.search,
        queryParameters: {
          if (q.isNotEmpty) 'q': q,
          'category': _selectedCategory,
          if (city.isNotEmpty) 'city': city,
          'page': _page,
          'limit': 10,
        },
      );

      final payload = res is Map && res['data'] is Map
          ? Map<String, dynamic>.from(res['data'] as Map)
          : (res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{});

      final rawResults = payload['results'] is Map
          ? Map<String, dynamic>.from(payload['results'] as Map)
          : <String, dynamic>{};
      final rawTotals = payload['totals'] is Map
          ? Map<String, dynamic>.from(payload['totals'] as Map)
          : <String, dynamic>{};

      final parsedResults = <String, List<Map<String, dynamic>>>{};
      for (final entry in rawResults.entries) {
        final list = (entry.value as List?)
                ?.whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList() ??
            <Map<String, dynamic>>[];
        if (resetPage) {
          parsedResults[entry.key] = list;
        } else {
          final existing = List<Map<String, dynamic>>.from(
            _results[entry.key] ?? const [],
          );
          existing.addAll(list);
          parsedResults[entry.key] = existing;
        }
      }

      final parsedTotals = <String, int>{};
      for (final entry in rawTotals.entries) {
        parsedTotals[entry.key] = (entry.value as num?)?.toInt() ?? 0;
      }

      if (!mounted) return;
      setState(() {
        _results = parsedResults;
        _totals = parsedTotals;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  bool get _hasMore {
    for (final cat in _categories.skip(1)) {
      final key = cat['key']!;
      if (_selectedCategory != 'all' && _selectedCategory != key) continue;
      final loaded = _results[key]?.length ?? 0;
      final total = _totals[key] ?? 0;
      if (loaded < total) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final recentSearches = ref.watch(recentSearchesProvider);
    final hasQuery =
        _queryController.text.trim().isNotEmpty || _cityController.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Search Playxera')),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                SmartSearchBar(
                  controller: _queryController,
                  onChanged: _onSearchChanged,
                  onSubmitted: (_) => _runSearch(resetPage: true),
                  onClear: () => _runSearch(resetPage: true),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _cityController,
                  onChanged: _onSearchChanged,
                  onSubmitted: (_) => _runSearch(resetPage: true),
                  decoration: InputDecoration(
                    hintText: context.tr('Filter by city (optional)'),
                    prefixIcon: const Icon(Icons.location_city_rounded, size: 18),
                    isDense: true,
                    suffixIcon: _cityController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 16),
                            onPressed: () {
                              _cityController.clear();
                              _runSearch(resetPage: true);
                            },
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final key = cat['key']!;
                final selected = _selectedCategory == key;
                return ChoiceChip(
                  label: Text(context.tr(cat['label']!)),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedCategory = key);
                    if (hasQuery) _runSearch(resetPage: true);
                  },
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _buildBody(context, recentSearches, hasQuery),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    List<String> recentSearches,
    bool hasQuery,
  ) {
    if (!hasQuery) {
      if (recentSearches.isEmpty) {
        return Center(
          child: Text(
            context.tr('Search across sports, grounds, academies, coaches, matches, tournaments, and products.'),
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium,
          ),
        );
      }
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Recent Searches'), style: AppTypography.h4),
              TextButton(
                onPressed: () =>
                    ref.read(recentSearchesProvider.notifier).clearAll(),
                child: Text(context.tr('Clear')),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: recentSearches.map((term) {
              return InputChip(
                label: Text(term),
                onPressed: () {
                  _queryController.text = term;
                  _runSearch(resetPage: true);
                },
                onDeleted: () =>
                    ref.read(recentSearchesProvider.notifier).removeSearch(term),
              );
            }).toList(),
          ),
        ],
      );
    }

    if (_isLoading && _results.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 40, color: AppColors.error),
              const SizedBox(height: 12),
              Text(context.tr('Unable to load search results.')),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _runSearch(resetPage: true),
                child: Text(context.tr('Retry')),
              ),
            ],
          ),
        ),
      );
    }

    final totalCount = _totals['total'] ?? 0;
    if (totalCount == 0 && !_isLoading) {
      return Center(
        child: Text(
          context.tr('No matching results found.'),
          style: AppTypography.bodyMedium,
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ..._buildCategorySection('sports', 'Sports'),
        ..._buildCategorySection('grounds', 'Grounds & Courts'),
        ..._buildCategorySection('academies', 'Academies'),
        ..._buildCategorySection('coaches', 'Coaches'),
        ..._buildCategorySection('matches', 'Matches'),
        ..._buildCategorySection('tournaments', 'Tournaments'),
        ..._buildCategorySection('products', 'Marketplace Products'),
        if (_hasMore)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: OutlinedButton(
              onPressed: _isLoading
                  ? null
                  : () {
                      _page += 1;
                      _runSearch(resetPage: false);
                    },
              child: _isLoading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.tr('Load More')),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildCategorySection(String key, String title) {
    final items = _results[key] ?? const [];
    if (items.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 6),
        child: Text(
          '${context.tr(title)} (${_totals[key] ?? items.length})',
          style: AppTypography.h4,
        ),
      ),
      ...items.map((item) => _buildResultTile(key, item)),
    ];
  }

  Widget _buildResultTile(String category, Map<String, dynamic> item) {
    final id = (item['id'] ?? '').toString();
    String title = '';
    String subtitle = '';
    IconData icon = Icons.sports_rounded;
    VoidCallback? onTap;

    switch (category) {
      case 'sports':
        title = (item['name'] ?? '').toString();
        subtitle = (item['description'] ?? 'Sport').toString();
        icon = Icons.sports_cricket_rounded;
        onTap = () => context.push('/sports/$id');
        break;
      case 'grounds':
        title = (item['name'] ?? '').toString();
        subtitle = [item['city'], item['groundType']]
            .where((e) => e != null && e.toString().isNotEmpty)
            .join(' • ');
        icon = Icons.stadium_rounded;
        onTap = () => context.push('/grounds/$id');
        break;
      case 'academies':
        title = (item['academyName'] ?? '').toString();
        subtitle = (item['city'] ?? item['address'] ?? 'Academy').toString();
        icon = Icons.school_rounded;
        onTap = () => context.push('/academies/$id');
        break;
      case 'coaches':
        final userMap = item['user'] is Map ? item['user'] as Map : {};
        title = (userMap['name'] ?? item['specialization'] ?? 'Coach').toString();
        subtitle = [item['specialization'], item['city']]
            .where((e) => e != null && e.toString().isNotEmpty)
            .join(' • ');
        icon = Icons.sports_rounded;
        onTap = () => context.push('/coaches/$id');
        break;
      case 'matches':
        title = (item['title'] ?? '').toString();
        subtitle = [item['city'], item['venue'], item['status']]
            .where((e) => e != null && e.toString().isNotEmpty)
            .join(' • ');
        icon = Icons.scoreboard_rounded;
        onTap = () => context.push('/matches/$id');
        break;
      case 'tournaments':
        title = (item['name'] ?? '').toString();
        subtitle = [item['city'], item['location'], item['status']]
            .where((e) => e != null && e.toString().isNotEmpty)
            .join(' • ');
        icon = Icons.emoji_events_rounded;
        onTap = () => context.push('/tournaments/$id');
        break;
      case 'products':
        title = (item['name'] ?? '').toString();
        final price = item['price'];
        subtitle = [
          item['brand'],
          item['category'],
          if (price != null) '₹$price',
        ].where((e) => e != null && e.toString().isNotEmpty).join(' • ');
        icon = Icons.shopping_bag_rounded;
        onTap = () => context.push('/product/$id');
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: subtitle.isNotEmpty
            ? Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis)
            : null,
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
