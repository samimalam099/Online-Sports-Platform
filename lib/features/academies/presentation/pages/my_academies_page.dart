import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading.dart';
import '../providers/booking_providers.dart';
import '../widgets/digital_membership_card.dart';

import '../../../../core/localization/app_localizations.dart';
class MyAcademiesPage extends ConsumerWidget {
  const MyAcademiesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membershipsAsync = ref.watch(myMembershipsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('My Academies')),
      ),
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.insetAllMd,
          child: membershipsAsync.when(
            data: (memberships) {
              if (memberships.isEmpty) {
                return AppEmptyView(
                  title: context.tr('No Active Enrollments'),
                  subtitle: context.tr('Explore available sports academies and practice sessions.'),
                  icon: Icons.school_outlined,
                  actionText: 'Browse Academies',
                  onAction: () => context.push('/academies'),
                );
              }

              return ListView.separated(
                itemCount: memberships.length,
                separatorBuilder: (_, __) => AppSpacing.gapLg,
                itemBuilder: (ctx, i) {
                  final mem = memberships[i];
                  return Column(
                    children: [
                      DigitalMembershipCard(membership: mem),
                      AppSpacing.gapSm,
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.fitness_center_rounded,
                                  size: 18),
                              label: Text(ctx.tr('Book Extra Training')),
                              onPressed: () => context.push(
                                  '/academy/${mem.academyId}/book-session'),
                            ),
                          ),
                          AppSpacing.gapSm,
                          Expanded(
                            child: AppButton(
                              text: ctx.tr('View Profile'),
                              variant: AppButtonVariant.outlined,
                              onPressed: () =>
                                  context.push('/academy/${mem.academyId}'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              );
            },
            loading: () =>
                AppLoading(message: context.tr('Loading active memberships...')),
            error: (err, _) => AppErrorView(message: err.toString()),
          ),
        ),
      ),
    );
  }
}
