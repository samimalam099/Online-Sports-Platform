import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../providers/sports_profile_providers.dart';
import '../widgets/sport_performance_profile_section.dart';

class PublicPlayerProfilePage extends ConsumerWidget {
  final String playerId;

  const PublicPlayerProfilePage({
    super.key,
    required this.playerId,
  });

  void _showShareSheet(BuildContext context, String shareText) {
    final encoded = Uri.encodeComponent(shareText);
    Future<void> openUri(String uriStr, String fallbackMsg) async {
      Navigator.of(context).pop();
      final uri = Uri.parse(uriStr);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      ).catchError((_) => false);
      if (!launched) {
        await Clipboard.setData(ClipboardData(text: shareText));
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(fallbackMsg),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
      }
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ctx.tr('Share Profile Via'),
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF25D366),
                  child: Icon(Icons.chat_rounded, color: Colors.white),
                ),
                title: const Text('WhatsApp',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Share name, ID, photo & performance'),
                onTap: () => openUri(
                  'https://wa.me/?text=$encoded',
                  'WhatsApp unavailable — profile details copied!',
                ),
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.sms_rounded, color: Colors.white),
                ),
                title: const Text('Messages / SMS',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () => openUri(
                  'sms:?body=$encoded',
                  'SMS unavailable — profile details copied!',
                ),
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.grey.shade200,
                  child: const Icon(Icons.copy_rounded, color: AppColors.primary),
                ),
                title: const Text('Copy Profile Details',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await Clipboard.setData(ClipboardData(text: shareText));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.tr('Profile link copied to share!')),
                      backgroundColor: AppColors.primaryGreen,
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final historyAsync = ref.watch(playerPublicHistoryProvider(playerId));
    final currentUser = ref.watch(currentUserProvider);
    final isOwnProfile = currentUser != null && currentUser.id == playerId;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Share Profile')),
      ),
      body: historyAsync.when(
        loading: () => AppLoading(message: context.tr('Loading player profile...')),
        error: (err, _) => AppErrorView(message: err.toString()),
        data: (bundle) {
          final profile = (bundle['profile'] as Map<String, dynamic>?) ?? {};
          final career = (bundle['career'] as Map<String, dynamic>?) ?? {};
          final matches = (bundle['matches'] as List<Map<String, dynamic>>?) ?? [];

          final userMap = profile['user'] is Map ? profile['user'] as Map : null;
          final rawName = (userMap?['name'] ??
                  career['name'] ??
                  (isOwnProfile ? currentUser.name : ''))
              .toString()
              .trim();
          final displayName =
              (rawName.isNotEmpty && rawName != 'Sports Platform User')
                  ? rawName
                  : context.tr('Player Profile');

          final rawSport = (profile['preferredSport'] ?? '').toString().trim();
          final rawExp = (profile['experience'] ?? '').toString().trim();
          final sportLine = [rawSport, rawExp].where((s) => s.isNotEmpty).join(' • ');

          final rawCode =
              (profile['playerCode'] ?? career['playerCode'] ?? '').toString().trim();
          final playerCode = rawCode.isNotEmpty
              ? rawCode
              : 'PX${playerId.length >= 5 ? playerId.substring(0, 5).toUpperCase() : playerId.toUpperCase()}';

          final rawAvatar = (profile['profileImage'] ?? '').toString().trim();
          final fullAvatarUrl =
              rawAvatar.isNotEmpty ? ImageUrlHelper.normalize(rawAvatar) : '';
          final perfData = isOwnProfile
              ? (ref.watch(playerPerformanceOverviewProvider(null)).valueOrNull ?? {})
              : const <String, dynamic>{};
          final totalMatches = (perfData['totalMatches'] as num?)?.toInt() ??
              (career['totalMatches'] as num?)?.toInt() ??
              matches.length;
          final wins = (perfData['wins'] as num?)?.toInt() ?? 0;
          final winRate = (perfData['winPercentage'] as num?)?.toInt() ??
              (totalMatches > 0 ? ((wins / totalMatches) * 100).round() : 0);

          final shareLines = <String>[
            '🏅 PlayXera Player Profile',
            'Name: $displayName',
            'Player ID: $playerCode',
            if (sportLine.isNotEmpty) 'Sport: $sportLine',
            'Performance Profile: $totalMatches Matches | $wins Wins | $winRate% Win Rate',
            if (fullAvatarUrl.isNotEmpty) 'Profile Photo: $fullAvatarUrl',
          ];
          final shareText = shareLines.join('\n');

          return SingleChildScrollView(
            padding: AppSpacing.insetAllMd,
            child: AppCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: AppColors.primary.withAlpha(35),
                        backgroundImage: fullAvatarUrl.isNotEmpty
                            ? NetworkImage(fullAvatarUrl)
                            : null,
                        child: fullAvatarUrl.isEmpty
                            ? const Icon(
                                Icons.person_rounded,
                                size: 36,
                                color: AppColors.primary,
                              )
                            : null,
                      ),
                      AppSpacing.gapMd,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (sportLine.isNotEmpty) ...[
                              AppSpacing.gapXs,
                              Text(
                                sportLine,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            AppSpacing.gapXs,
                            InkWell(
                              onTap: () async {
                                await Clipboard.setData(ClipboardData(text: playerCode));
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('ID copied: $playerCode'),
                                    backgroundColor: AppColors.primaryGreen,
                                  ),
                                );
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'ID: $playerCode',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: AppColors.secondary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.copy_rounded,
                                    size: 13,
                                    color: AppColors.secondary,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gapMd,
                  Row(
                    children: [
                      _PerfTile(label: context.tr('Matches'), value: '$totalMatches'),
                      _PerfTile(label: context.tr('Wins'), value: '$wins'),
                      _PerfTile(label: context.tr('Win Rate'), value: '$winRate%'),
                    ],
                  ),
                  AppSpacing.gapMd,
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: Text(
                      context.tr('Share My Profile'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: () => _showShareSheet(context, shareText),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PerfTile extends StatelessWidget {
  final String label;
  final String value;

  const _PerfTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.grey,
                ),
          ),
        ],
      ),
    );
  }
}
