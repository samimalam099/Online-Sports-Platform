import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/providers/core_providers.dart';
import '../../domain/entities/sport_role_info.dart';

import '../../../../core/localization/app_localizations.dart';
List<Map<String, dynamic>> _extractPlayerList(dynamic res) {
  if (res == null) return [];
  if (res is List) {
    return res
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }
  if (res is Map) {
    if (res['data'] is List) {
      return (res['data'] as List)
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
    }
    if (res['data'] is Map && (res['data'] as Map)['data'] is List) {
      return ((res['data'] as Map)['data'] as List)
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
    }
  }
  return [];
}

final playerSearchProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((
  ref,
  query,
) async {
  final trimmed = query.trim();
  if (trimmed.isEmpty) return [];
  try {
    final apiClient = ref.watch(apiClientProvider);
    final res = await apiClient.get(
      '/players/search',
      queryParameters: {'q': trimmed},
    );
    return _extractPlayerList(res);
  } catch (_) {
    return [];
  }
});

class PlayerSearchBottomSheet extends ConsumerStatefulWidget {
  final String sportId;
  final String sportName;
  final Set<String> existingUserIds;
  final void Function(Map<String, dynamic> player) onPlayerAdded;

  const PlayerSearchBottomSheet({
    super.key,
    required this.sportId,
    required this.sportName,
    required this.existingUserIds,
    required this.onPlayerAdded,
  });

  static Future<void> show(
    BuildContext context, {
    required String sportId,
    required String sportName,
    required Set<String> existingUserIds,
    required void Function(Map<String, dynamic> player) onPlayerAdded,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => PlayerSearchBottomSheet(
        sportId: sportId,
        sportName: sportName,
        existingUserIds: existingUserIds,
        onPlayerAdded: onPlayerAdded,
      ),
    );
  }

  @override
  ConsumerState<PlayerSearchBottomSheet> createState() =>
      _PlayerSearchBottomSheetState();
}

class _PlayerSearchBottomSheetState
    extends ConsumerState<PlayerSearchBottomSheet> {
  final _searchQueryController = TextEditingController();
  String _currentQuery = '';
  Timer? _debounceTimer;
  final Map<String, SportRoleInfo> _selectedRolesByUserId = {};
  late final Set<String> _addedUserIds = {...widget.existingUserIds};

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchQueryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final availableRoles = getSportRoles(widget.sportId, widget.sportName);
    final searchAsync = ref.watch(playerSearchProvider(_currentQuery));

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 20,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.80,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Modal Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.person_search_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('Search Registered Player'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        context.tr('Search by Name, Player ID (PX-IND-xxxxxx), or Mobile'),
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _debounceTimer?.cancel();
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Search Input Box
            TextField(
              controller: _searchQueryController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: context.tr('Type Name, PX-IND ID, or Mobile...'),
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _currentQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _debounceTimer?.cancel();
                          _searchQueryController.clear();
                          setState(() => _currentQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (val) {
                _debounceTimer?.cancel();
                _debounceTimer = Timer(const Duration(milliseconds: 250), () {
                  if (mounted) {
                    setState(() => _currentQuery = val.trim());
                  }
                });
              },
            ),
            const SizedBox(height: 12),

            // Results List & Empty States
            Expanded(
              child: _currentQuery.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(20),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.person_search_rounded,
                                  size: 48,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                context.tr('Type to Search Registered Players'),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                context.tr('Enter Name, PX-IND Player ID (e.g. PX-IND-787831), or Mobile number to search registered Playxera user accounts.'),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : searchAsync.when(
                      data: (players) {
                        if (players.isEmpty) {
                          return Center(
                            child: SingleChildScrollView(
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.no_accounts_outlined,
                                      size: 56,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      context.tr('Player Not Found'),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      context.tr('No registered Playxera account matches "{currentQuery}". Manual guest additions are strictly blocked.', {'currentQuery': '$_currentQuery'}),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.share_rounded,
                                        size: 16,
                                      ),
                                      label: Text(
                                        context.tr('Invite Player to Playxera'),
                                      ),
                                      onPressed: () {
                                        Clipboard.setData(
                                          ClipboardData(
                                            text:
                                                context.tr('Join me on Playxera! Register your account to participate in sports tournaments: https://playxera.com/app'),
                                          ),
                                        );
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              context.tr('Invite link copied to clipboard! Share it with your teammate.'),
                                            ),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Text(
                                _currentQuery.isEmpty
                                    ? context.tr('Registered Playxera Players ({length}):', {'length': '${players.length}'})
                                    : context.tr('Search Results for "{currentQuery}" ({length}):', {'currentQuery': '$_currentQuery', 'length': '${players.length}'}),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            Expanded(
                              child: ListView.builder(
                                itemCount: players.length,
                                itemBuilder: (modalCtx, index) {
                                  final p = players[index];
                                  final userId =
                                      (p['userId'] ?? p['id']).toString();
                                  final name = (p['name'] ??
                                          p['user']?['name'] ??
                                          'Registered Player')
                                      .toString();
                                  final playerCode = (p['playerCode'] ??
                                          'PX-IND-${userId.substring(0, 6).toUpperCase()}')
                                      .toString();
                                  final mobile = (p['mobile'] ??
                                          p['user']?['mobile'] ??
                                          '')
                                      .toString();

                                  final isAlreadyAdded =
                                      _addedUserIds.contains(userId);

                                  final selectedRole =
                                      _selectedRolesByUserId[userId] ??
                                          availableRoles.firstWhere(
                                            (r) =>
                                                r.role.toLowerCase() ==
                                                (p['primaryPosition'] ??
                                                        p['role'] ??
                                                        '')
                                                    .toString()
                                                    .toLowerCase(),
                                            orElse: () => availableRoles.first,
                                          );

                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      side: BorderSide(
                                        color: isAlreadyAdded
                                            ? Colors.green.withAlpha(100)
                                            : Colors.grey.withAlpha(40),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 22,
                                                backgroundColor: AppColors
                                                    .primary
                                                    .withAlpha(30),
                                                child: Text(
                                                  name.isNotEmpty
                                                      ? name[0].toUpperCase()
                                                      : 'P',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: AppColors.primary,
                                                    fontSize: 18,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Text(
                                                            name,
                                                            style:
                                                                const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontSize: 15,
                                                            ),
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 8,
                                                            vertical: 3,
                                                          ),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors.green
                                                                .withAlpha(25),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                              10,
                                                            ),
                                                            border: Border.all(
                                                              color: Colors
                                                                  .green
                                                                  .withAlpha(
                                                                100,
                                                              ),
                                                            ),
                                                          ),
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Icon(
                                                                Icons
                                                                    .check_circle_rounded,
                                                                size: 11,
                                                                color: Colors
                                                                    .green,
                                                              ),
                                                              SizedBox(
                                                                width: 4,
                                                              ),
                                                              Text(
                                                                context.tr('Registered Player'),
                                                                style:
                                                                    TextStyle(
                                                                  fontSize: 10,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: Colors
                                                                      .green,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Row(
                                                      children: [
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 6,
                                                            vertical: 2,
                                                          ),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: AppColors
                                                                .primary
                                                                .withAlpha(20),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                              6,
                                                            ),
                                                          ),
                                                          child: Text(
                                                            playerCode,
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color: AppColors
                                                                  .primary,
                                                            ),
                                                          ),
                                                        ),
                                                        if (mobile.isNotEmpty)
                                                          Text(
                                                            ' •  $mobile',
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 11,
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          const Divider(height: 1),
                                          const SizedBox(height: 10),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: DropdownButtonFormField<
                                                    SportRoleInfo>(
                                                  value: selectedRole,
                                                  isExpanded: true,
                                                  isDense: true,
                                                  decoration:
                                                      InputDecoration(
                                                    labelText: context.tr('Assign Role'),
                                                    border:
                                                        OutlineInputBorder(),
                                                    contentPadding:
                                                        EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 8,
                                                    ),
                                                  ),
                                                  items:
                                                      availableRoles.map((r) {
                                                    return DropdownMenuItem<
                                                        SportRoleInfo>(
                                                      value: r,
                                                      child: Text(
                                                        '${r.icon} ${r.role}',
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    );
                                                  }).toList(),
                                                  onChanged: (val) {
                                                    if (val != null) {
                                                      setState(() {
                                                        _selectedRolesByUserId[
                                                            userId] = val;
                                                      });
                                                    }
                                                  },
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              ElevatedButton.icon(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      isAlreadyAdded
                                                          ? Colors.green
                                                          : AppColors.primary,
                                                  foregroundColor: Colors.white,
                                                  disabledBackgroundColor:
                                                      Colors.green,
                                                  disabledForegroundColor:
                                                      Colors.white,
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 10,
                                                    vertical: 10,
                                                  ),
                                                ),
                                                icon: Icon(
                                                  isAlreadyAdded
                                                      ? Icons
                                                          .check_circle_rounded
                                                      : Icons.add_rounded,
                                                  size: 16,
                                                ),
                                                label: Text(
                                                  isAlreadyAdded
                                                      ? context.tr('Added')
                                                      : context.tr('Add'),
                                                ),
                                                onPressed: isAlreadyAdded
                                                    ? null
                                                    : () {
                                                        widget.onPlayerAdded({
                                                          'userId': userId,
                                                          'name': name,
                                                          'playerCode':
                                                              playerCode,
                                                          'contactNo': mobile,
                                                          'role':
                                                              selectedRole.role,
                                                          'icon':
                                                              selectedRole.icon,
                                                        });
                                                        setState(() {
                                                          _addedUserIds
                                                              .add(userId);
                                                        });
                                                        ScaffoldMessenger.of(
                                                          context,
                                                        ).hideCurrentSnackBar();
                                                        ScaffoldMessenger.of(
                                                          context,
                                                        ).showSnackBar(
                                                          SnackBar(
                                                            content: Row(
                                                              children: [
                                                                const Icon(
                                                                  Icons
                                                                      .check_circle,
                                                                  color: Colors
                                                                      .white,
                                                                  size: 18,
                                                                ),
                                                                const SizedBox(
                                                                  width: 8,
                                                                ),
                                                                Expanded(
                                                                  child: Text(
                                                                    context.tr('Added {name} ({playerCode}) as {role}', {'name': '$name', 'playerCode': '$playerCode', 'role': '${selectedRole.role}'}),
                                                                    style:
                                                                        const TextStyle(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            backgroundColor:
                                                                Colors.green
                                                                    .shade700,
                                                            duration:
                                                                const Duration(
                                                              seconds: 2,
                                                            ),
                                                            behavior:
                                                                SnackBarBehavior
                                                                    .floating,
                                                          ),
                                                        );
                                                      },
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
                        );
                      },
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (err, _) => Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
