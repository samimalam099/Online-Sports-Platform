import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/tournament_enums.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../organizer/presentation/providers/organizer_dashboard_provider.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../providers/tournament_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class MyTournamentsPage extends ConsumerWidget {
  const MyTournamentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myRegsAsync = ref.watch(myRegistrationsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('My Tournaments'))),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(myRegistrationsProvider);
        },
        child: myRegsAsync.when(
          data: (registrations) {
            if (registrations.isEmpty) {
              return SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: 400,
                  child: Center(
                    child: Text(context.tr('No registered tournaments found.')),
                  ),
                ),
              );
            }

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: registrations.length,
              itemBuilder: (context, index) {
                final reg = registrations[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(reg.tournamentName,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        'Registration #: ${reg.id}\nRegistered: ${reg.createdAt.toString().split(" ")[0]}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: reg.status == RegistrationStatus.approved
                                ? Colors.green.shade100
                                : reg.status == RegistrationStatus.cancelled
                                    ? Colors.red.shade100
                                    : Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            reg.status.name.toUpperCase(),
                            style: TextStyle(
                              color: reg.status == RegistrationStatus.approved
                                  ? Colors.green.shade800
                                  : reg.status == RegistrationStatus.cancelled
                                      ? Colors.red.shade800
                                      : Colors.orange.shade800,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        if (reg.status != RegistrationStatus.cancelled) ...[
                          const SizedBox(width: 4),
                          IconButton(
                            icon: const Icon(Icons.cancel_outlined, color: Colors.red, size: 20),
                            tooltip: context.tr('Cancel Registration'),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text(ctx.tr('Cancel Tournament Registration')),
                                  content: Text(
                                    ctx.tr('Are you sure you want to cancel your registration for {tournamentName}?', {'tournamentName': '${reg.tournamentName}'}),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, false),
                                      child: Text(ctx.tr('Keep')),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: Text(ctx.tr('Confirm Cancel'), style: TextStyle(color: Colors.white)),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm == true) {
                                try {
                                  await ref
                                      .read(tournamentRemoteDataSourceProvider)
                                      .updateRegistrationStatus(
                                        tournamentId: reg.tournamentId,
                                        registrationId: reg.id,
                                        status: 'CANCELLED',
                                      );

                                  ref.invalidate(myRegistrationsProvider);
                                  ref.invalidate(userWalletProvider);
                                  ref.invalidate(notificationsListProvider);
                                  ref.invalidate(unreadNotificationCountProvider);
                                  ref.invalidate(organizerDashboardDataProvider);

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(context.tr('Registration cancelled. Notification sent.')),
                                        backgroundColor: Colors.orange,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(context.tr('Failed to cancel: {e}', {'e': '$e'}))),
                                    );
                                  }
                                }
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                    onTap: () => context.push('/tournament/${reg.tournamentId}'),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: 400,
              child: Center(child: Text(context.tr('Error: {err}', {'err': '$err'}))),
            ),
          ),
        ),
      ),
    );
  }
}
