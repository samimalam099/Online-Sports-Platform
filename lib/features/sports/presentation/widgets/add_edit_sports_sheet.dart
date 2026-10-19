import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/sports_providers.dart';

class AddEditSportsSheet extends ConsumerStatefulWidget {
  const AddEditSportsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddEditSportsSheet(),
    );
  }

  @override
  ConsumerState<AddEditSportsSheet> createState() => _AddEditSportsSheetState();
}

class _AddEditSportsSheetState extends ConsumerState<AddEditSportsSheet> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _customSportController = TextEditingController();
  String _searchQuery = '';
  bool _showCustomInput = false;

  static const List<Map<String, String>> _availableSports = [
    {'name': 'Archery', 'emoji': '🏹'},
    {'name': 'Athletics', 'emoji': '🏃'},
    {'name': 'Badminton', 'emoji': '🏸'},
    {'name': 'Basketball', 'emoji': '🏀'},
    {'name': 'Boxing', 'emoji': '🥊'},
    {'name': 'Chess', 'emoji': '♟️'},
    {'name': 'Cricket', 'emoji': '🏏'},
    {'name': 'Cycling', 'emoji': '🚴'},
    {'name': 'Esports', 'emoji': '🎮'},
    {'name': 'Fitness', 'emoji': '🏋️'},
    {'name': 'Football', 'emoji': '⚽'},
    {'name': 'Golf', 'emoji': '⛳'},
    {'name': 'Gymnastics', 'emoji': '🤸'},
    {'name': 'Handball', 'emoji': '🤾'},
    {'name': 'Hockey', 'emoji': '🏑'},
    {'name': 'Kabaddi', 'emoji': '🤼'},
    {'name': 'Kho-Kho', 'emoji': '🏃'},
    {'name': 'MMA', 'emoji': '🥋'},
    {'name': 'Padel', 'emoji': '🎾'},
    {'name': 'Pickleball', 'emoji': '🏓'},
    {'name': 'Rugby', 'emoji': '🏉'},
    {'name': 'Shooting', 'emoji': '🎯'},
    {'name': 'Skating', 'emoji': '🛼'},
    {'name': 'Snooker', 'emoji': '🎱'},
    {'name': 'Squash', 'emoji': '🎾'},
    {'name': 'Swimming', 'emoji': '🏊'},
    {'name': 'Table Tennis', 'emoji': '🏓'},
    {'name': 'Tennis', 'emoji': '🎾'},
    {'name': 'Volleyball', 'emoji': '🏐'},
    {'name': 'Wrestling', 'emoji': '🤼'},
    {'name': 'Yoga', 'emoji': '🧘'},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _customSportController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedSports = ref.watch(userPreferredSportsProvider);

    final filteredSports = _availableSports.where((s) {
      return s['name']!.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withAlpha(80),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Your Sports Preferences', style: AppTypography.h3),
                    const SizedBox(height: 2),
                    Text(
                      'Select the sports you play or want to book',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextMuted
                            : AppColors.lightTextMuted,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search sport (e.g. Cricket, Tennis...)',
                prefixIcon:
                    const Icon(Icons.search_rounded, color: AppColors.primary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                filled: true,
                fillColor: isDark
                    ? AppColors.darkSurfaceVariant
                    : AppColors.lightSurfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${selectedSports.length} Selected',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _showCustomInput = !_showCustomInput;
                    });
                  },
                  icon: Icon(
                    _showCustomInput ? Icons.remove_rounded : Icons.add_rounded,
                    size: 16,
                    color: AppColors.primaryGreen,
                  ),
                  label: Text(
                    _showCustomInput ? 'Cancel Custom' : '+ Add Custom Sport',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_showCustomInput) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customSportController,
                      decoration: InputDecoration(
                        hintText: 'Enter sport name (e.g. Skating)',
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        filled: true,
                        fillColor: isDark
                            ? AppColors.darkSurfaceVariant
                            : AppColors.lightSurfaceVariant,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                    onPressed: () {
                      final customName = _customSportController.text.trim();
                      if (customName.isNotEmpty) {
                        ref
                            .read(userPreferredSportsProvider.notifier)
                            .addSport(customName);
                        _customSportController.clear();
                        setState(() {
                          _showCustomInput = false;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Added "$customName" to your sports!'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    child: const Text('Add'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.8,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: filteredSports.length,
              itemBuilder: (context, index) {
                final sport = filteredSports[index];
                final name = sport['name']!;
                final emoji = sport['emoji']!;
                final isSelected = selectedSports.contains(name);

                return InkWell(
                  onTap: () {
                    ref
                        .read(userPreferredSportsProvider.notifier)
                        .toggleSport(name);
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withAlpha(20)
                          : (isDark
                              ? AppColors.darkSurfaceVariant
                              : AppColors.lightSurfaceVariant),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            isSelected ? AppColors.primary : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(emoji, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            name,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.primary
                                  : (isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primary,
                            size: 18,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Save Preferences (${selectedSports.length} Selected)',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
