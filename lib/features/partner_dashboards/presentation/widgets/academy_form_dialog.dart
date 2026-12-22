import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../academies/data/models/academy_model.dart';
import '../pages/add_edit_academy_page.dart';

/// Opens the full 4-step Academy registration/edit flow matching Ground details.
class AcademyFormDialog {
  static Future<bool?> show(
    BuildContext context,
    WidgetRef ref, {
    AcademyModel? academy,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddEditAcademyPage(academy: academy),
      ),
    );
  }
}
