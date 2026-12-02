import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../domain/entities/coach_session_note.dart';
import '../../../presentation/providers/partner_providers.dart';
import '../../../../auth/presentation/providers/auth_notifier.dart';

import '../../../../../core/localization/app_localizations.dart';
class CoachNotesPage extends ConsumerWidget {
  const CoachNotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coachId = ref.watch(currentUserProvider)?.id ?? '';
    final notesAsync = ref.watch(coachNotesProvider(coachId));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Private Session Notes')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddNoteDialog(context, ref, coachId),
        icon: const Icon(Icons.edit_note_rounded),
        label: Text(context.tr('Add Note')),
      ),
      body: notesAsync.when(
        data: (notes) {
          if (notes.isEmpty) {
            return Center(child: Text(context.tr('No session notes recorded yet.')));
          }

          return ListView.builder(
            padding: AppSpacing.insetAllMd,
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final n = notes[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: AppSpacing.insetAllMd,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(context.tr('Player ID: {playerId}', {'playerId': '${n.playerId}'}),
                              style: AppTypography.h3),
                          Text(n.createdAt.toString().substring(0, 10),
                              style: AppTypography.caption),
                        ],
                      ),
                      AppSpacing.gapSm,
                      Container(
                        width: double.infinity,
                        padding: AppSpacing.insetAllSm,
                        decoration: BoxDecoration(
                          color: Colors.amber.withAlpha(15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(n.notes, style: AppTypography.bodyMedium),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(context.tr('Error loading notes: {err}', {'err': '$err'}))),
      ),
    );
  }

  void _showAddNoteDialog(BuildContext context, WidgetRef ref, String coachId) {
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text(context.tr('Add Private Session Note')),
          content: TextField(
            controller: noteCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: context.tr('Enter observation, technique focus, or drills...'),
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(context.tr('Cancel')),
            ),
            ElevatedButton(
              onPressed: () async {
                if (noteCtrl.text.trim().isEmpty) return;
                final note = CoachSessionNote(
                  id: 'note_${DateTime.now().millisecondsSinceEpoch}',
                  coachId: coachId,
                  playerId: '',
                  bookingId: '',
                  notes: noteCtrl.text.trim(),
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );
                await ref
                    .read(coachNotesProvider(coachId).notifier)
                    .createNote(note);
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              },
              child: Text(context.tr('Save Note')),
            ),
          ],
        );
      },
    );
  }
}
