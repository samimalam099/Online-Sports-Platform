import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../providers/core_providers.dart';

/// Represents a standardized location suggestion returned by backend location search
class LocationSuggestion {
  final String id;
  final String name;
  final String address;
  final String? city;
  final String? state;
  final double latitude;
  final double longitude;
  final String type;
  final double? distanceKm;
  final String? distanceText;

  const LocationSuggestion({
    required this.id,
    required this.name,
    required this.address,
    this.city,
    this.state,
    required this.latitude,
    required this.longitude,
    this.type = 'LOCATION',
    this.distanceKm,
    this.distanceText,
  });

  factory LocationSuggestion.fromJson(Map<String, dynamic> json) {
    return LocationSuggestion(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      type: json['type']?.toString() ?? 'LOCATION',
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      distanceText: json['distanceText']?.toString(),
    );
  }

  static List<LocationSuggestion> listFromJson(dynamic res) {
    if (res == null) return [];
    dynamic list;
    if (res is List) {
      list = res;
    } else if (res is Map) {
      if (res['data'] is List) {
        list = res['data'];
      } else if (res['data'] is Map && res['data']['data'] is List) {
        list = res['data']['data'];
      }
    }
    if (list is! List) return [];
    return list
        .whereType<Map>()
        .map((m) => LocationSuggestion.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  @override
  String toString() => name;
}

/// Popular prominent stadiums and sports venues for instant zero-latency suggestions
const List<LocationSuggestion> kDefaultPopularVenues = [
  LocationSuggestion(
    id: 'venue_sms_jaipur',
    name: 'Sawai Mansingh (SMS) Stadium',
    address: 'Ambedkar Circle, Jan Path, Lal Kothi, Jaipur, Rajasthan 302005',
    city: 'Jaipur',
    state: 'Rajasthan',
    latitude: 26.8924,
    longitude: 75.8052,
    type: 'STADIUM',
  ),
  LocationSuggestion(
    id: 'venue_skit_jaipur',
    name: 'SKIT Cricket Ground (Swami Keshwanand)',
    address: 'Ram Nagariya Road, SKIT Campus, Jagatpura, Jaipur, Rajasthan 302017',
    city: 'Jaipur',
    state: 'Rajasthan',
    latitude: 26.8229,
    longitude: 75.8660,
    type: 'GROUND',
  ),
  LocationSuggestion(
    id: 'venue_ru_jaipur',
    name: 'Rajasthan University Sports Complex',
    address: 'JLN Marg, Near Gandhi Circle, Jaipur, Rajasthan 302004',
    city: 'Jaipur',
    state: 'Rajasthan',
    latitude: 26.8898,
    longitude: 75.8153,
    type: 'SPORTS_COMPLEX',
  ),
  LocationSuggestion(
    id: 'venue_wankhede_mumbai',
    name: 'Wankhede Stadium',
    address: 'Vinoo Mankad Rd, Churchgate, Mumbai, Maharashtra 400020',
    city: 'Mumbai',
    state: 'Maharashtra',
    latitude: 18.9389,
    longitude: 72.8258,
    type: 'STADIUM',
  ),
  LocationSuggestion(
    id: 'venue_modi_ahmedabad',
    name: 'Narendra Modi Stadium',
    address: 'Stadium Rd, Motera, Ahmedabad, Gujarat 380005',
    city: 'Ahmedabad',
    state: 'Gujarat',
    latitude: 23.0917,
    longitude: 72.5975,
    type: 'STADIUM',
  ),
  LocationSuggestion(
    id: 'venue_eden_kolkata',
    name: 'Eden Gardens Stadium',
    address: 'B.B.D. Bagh, Kolkata, West Bengal 700021',
    city: 'Kolkata',
    state: 'West Bengal',
    latitude: 22.5646,
    longitude: 88.3433,
    type: 'STADIUM',
  ),
  LocationSuggestion(
    id: 'venue_arun_delhi',
    name: 'Arun Jaitley Stadium',
    address: 'Bahadur Shah Zafar Marg, Feroze Shah Kotla, New Delhi 110002',
    city: 'New Delhi',
    state: 'Delhi',
    latitude: 28.6377,
    longitude: 77.2423,
    type: 'STADIUM',
  ),
  LocationSuggestion(
    id: 'venue_chinnaswamy_blr',
    name: 'M. Chinnaswamy Stadium',
    address: 'Cubbon Road, Shivaji Nagar, Bengaluru, Karnataka 560001',
    city: 'Bengaluru',
    state: 'Karnataka',
    latitude: 12.9788,
    longitude: 77.5996,
    type: 'STADIUM',
  ),
  LocationSuggestion(
    id: 'venue_chepauk_chennai',
    name: 'MA Chidambaram Stadium (Chepauk)',
    address: 'Wallajah Rd, Chepauk, Triplicane, Chennai, Tamil Nadu 600005',
    city: 'Chennai',
    state: 'Tamil Nadu',
    latitude: 13.0628,
    longitude: 80.2794,
    type: 'STADIUM',
  ),
  LocationSuggestion(
    id: 'venue_rajiv_hyd',
    name: 'Rajiv Gandhi International Cricket Stadium',
    address: 'Ramanthapur Rd, Uppal, Hyderabad, Telangana 500039',
    city: 'Hyderabad',
    state: 'Telangana',
    latitude: 17.4065,
    longitude: 78.5591,
    type: 'STADIUM',
  ),
];

/// Interactive Auto-Complete Input Field with Live Backend & Map Geocoding Suggestions
class LocationAutocompleteField extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final String? hintText;
  final Widget? prefixIcon;
  final double? userLat;
  final double? userLng;
  final String? Function(String?)? validator;
  final ValueChanged<LocationSuggestion>? onSuggestionSelected;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool allowCustomEntry;
  final String? helperText;

  const LocationAutocompleteField({
    super.key,
    required this.controller,
    this.labelText = 'Venue / Address *',
    this.hintText = 'Search location, ground, landmark...',
    this.prefixIcon = const Icon(Icons.location_on_outlined),
    this.userLat,
    this.userLng,
    this.validator,
    this.onSuggestionSelected,
    this.focusNode,
    this.autofocus = false,
    this.allowCustomEntry = false,
    this.helperText,
  });

  @override
  ConsumerState<LocationAutocompleteField> createState() =>
      _LocationAutocompleteFieldState();
}

class _LocationAutocompleteFieldState
    extends ConsumerState<LocationAutocompleteField> {
  late final FocusNode _effectiveFocusNode;
  final Map<String, List<LocationSuggestion>> _cache = {};
  int _searchVersion = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode = widget.focusNode ?? FocusNode();
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _effectiveFocusNode.dispose();
    }
    super.dispose();
  }

  List<LocationSuggestion> _mergeSuggestions(
    List<LocationSuggestion> list1,
    List<LocationSuggestion> list2,
  ) {
    final merged = <LocationSuggestion>[];
    final seen = <String>{};

    for (final item in [...list2, ...list1]) {
      final key = '${item.name.toLowerCase()}_${item.latitude.toStringAsFixed(3)}';
      if (!seen.contains(key)) {
        seen.add(key);
        merged.add(item);
      }
    }
    return merged.take(10).toList();
  }

  List<LocationSuggestion> _withCustomOption(
    List<LocationSuggestion> suggestions,
    String query,
  ) {
    final q = query.trim();
    if (!widget.allowCustomEntry || q.length < 2) return suggestions;
    final hasExactMatch =
        suggestions.any((s) => s.name.toLowerCase() == q.toLowerCase());
    if (hasExactMatch) return suggestions;
    return [
      ...suggestions,
      LocationSuggestion(
        id: 'custom_manual',
        name: q,
        address: 'Not listed on Google? Use this venue name manually',
        latitude: 0,
        longitude: 0,
        type: 'CUSTOM',
      ),
    ];
  }

  Future<Iterable<LocationSuggestion>> _fetchSuggestions(String query) async {
    final q = query.trim();
    if (q.isEmpty) {
      return kDefaultPopularVenues;
    }

    final lowerQ = q.toLowerCase();
    final localMatches = kDefaultPopularVenues.where((v) {
      return v.name.toLowerCase().contains(lowerQ) ||
          v.address.toLowerCase().contains(lowerQ) ||
          (v.city?.toLowerCase().contains(lowerQ) ?? false);
    }).toList();

    if (q.length < 2) {
      return localMatches;
    }

    final cacheKey =
        '${lowerQ}_${widget.userLat?.toStringAsFixed(2)}_${widget.userLng?.toStringAsFixed(2)}';
    if (_cache.containsKey(cacheKey)) {
      return _withCustomOption(_mergeSuggestions(localMatches, _cache[cacheKey]!), q);
    }

    final version = ++_searchVersion;
    await Future.delayed(const Duration(milliseconds: 350));
    if (version != _searchVersion || !mounted) {
      return _withCustomOption(localMatches, q);
    }

    setState(() => _isLoading = true);

    try {
      final apiClient = ref.read(apiClientProvider);
      final queryParams = <String, dynamic>{'q': q};
      if (widget.userLat != null && widget.userLng != null) {
        queryParams['latitude'] = widget.userLat.toString();
        queryParams['longitude'] = widget.userLng.toString();
      }

      final res = await apiClient.get(
        '/locations/search',
        queryParameters: queryParams,
      );

      final items = LocationSuggestion.listFromJson(res);
      _cache[cacheKey] = items;

      if (version != _searchVersion) {
        return _withCustomOption(localMatches, q);
      }
      return _withCustomOption(_mergeSuggestions(localMatches, items), q);
    } catch (_) {
      return _withCustomOption(localMatches, q);
    } finally {
      if (mounted && version == _searchVersion) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        return RawAutocomplete<LocationSuggestion>(
          focusNode: _effectiveFocusNode,
          textEditingController: widget.controller,
          displayStringForOption: (LocationSuggestion option) => option.name,
          optionsBuilder: (TextEditingValue textEditingValue) {
            return _fetchSuggestions(textEditingValue.text);
          },
          onSelected: (LocationSuggestion selection) {
            widget.controller.text = selection.name;
            widget.onSuggestionSelected?.call(selection);
          },
          fieldViewBuilder:
              (context, textController, focusNode, onEditingComplete) {
            return ValueListenableBuilder<TextEditingValue>(
              valueListenable: textController,
              builder: (context, value, child) {
                final hasText = value.text.isNotEmpty;
                return TextFormField(
                  controller: textController,
                  focusNode: focusNode,
                  autofocus: widget.autofocus,
                  decoration: InputDecoration(
                    labelText: widget.labelText,
                    hintText: widget.hintText,
                    helperText: widget.helperText,
                    prefixIcon: widget.prefixIcon,
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_isLoading)
                          const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        if (hasText)
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              textController.clear();
                              setState(() {});
                            },
                          ),
                      ],
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  validator: widget.validator,
                  onEditingComplete: onEditingComplete,
                );
              },
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(14),
                shadowColor: Colors.black38,
                child: Container(
                  width: constraints.maxWidth,
                  constraints: const BoxConstraints(maxHeight: 280),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    shrinkWrap: true,
                    itemCount: options.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      indent: 52,
                      color: isDark ? Colors.white10 : Colors.black.withAlpha(12),
                    ),
                    itemBuilder: (context, index) {
                      final option = options.elementAt(index);
                      final isCustom = option.type == 'CUSTOM';
                      final isGroundOrVenue = option.type == 'GROUND' ||
                          option.type == 'STADIUM' ||
                          option.type == 'VENUE' ||
                          option.type == 'SPORTS_COMPLEX';

                      return InkWell(
                        onTap: () => onSelected(option),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Left Icon & Distance Column
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(7),
                                    decoration: BoxDecoration(
                                      color: isGroundOrVenue
                                          ? AppColors.primary.withAlpha(25)
                                          : (isDark
                                              ? Colors.white10
                                              : Colors.blueGrey.withAlpha(25)),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isCustom
                                          ? Icons.edit_location_alt_rounded
                                          : isGroundOrVenue
                                              ? Icons.stadium_rounded
                                              : Icons.location_on_rounded,
                                      size: 18,
                                      color: isCustom
                                          ? AppColors.primaryGreen
                                          : isGroundOrVenue
                                              ? AppColors.primary
                                              : (isDark
                                                  ? Colors.white70
                                                  : const Color(0xFF475569)),
                                    ),
                                  ),
                                  if (option.distanceText != null) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      option.distanceText!,
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? Colors.white54
                                            : Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(width: 12),

                              // Title, Address & Badges
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            isCustom ? 'Use "${option.name}"' : option.name,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (option.type.isNotEmpty) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: isGroundOrVenue
                                                  ? AppColors.primary.withAlpha(20)
                                                  : (isDark
                                                      ? Colors.white12
                                                      : Colors.black.withAlpha(10)),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              option.type,
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w600,
                                                color: isGroundOrVenue
                                                    ? AppColors.primary
                                                    : (isDark
                                                        ? Colors.white70
                                                        : Colors.black54),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      option.address,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: isDark
                                            ? Colors.white60
                                            : const Color(0xFF64748B),
                                        height: 1.25,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 8),
                              const Icon(
                                Icons.north_west_rounded,
                                size: 15,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
