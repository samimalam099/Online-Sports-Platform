import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';

class GroundBasicInfoForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController pricePerHourController;
  final TextEditingController weekendPriceController;
  final TextEditingController peakHourPriceController;
  final String groundType;
  final String selectedEnvironment;
  final ValueChanged<String> onGroundTypeChanged;
  final ValueChanged<String> onEnvironmentChanged;

  const GroundBasicInfoForm({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.descriptionController,
    required this.pricePerHourController,
    required this.weekendPriceController,
    required this.peakHourPriceController,
    required this.groundType,
    required this.selectedEnvironment,
    required this.onGroundTypeChanged,
    required this.onEnvironmentChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Ground Details'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: nameController,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? context.tr('Enter ground name') : null,
            decoration: InputDecoration(
              labelText: context.tr('Ground Name *'),
              hintText: context.tr('e.g. Apex Sports Arena'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: descriptionController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: context.tr('Description / Overview'),
              hintText: context.tr('Describe pitch quality, lighting, parking facilities...'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          // Ground Environment Selector (Indoor / Outdoor / Covered)
          Text(
            context.tr('Court / Field Environment'),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Row(
            children: ['OUTDOOR', 'INDOOR', 'COVERED_TURF'].map((env) {
              final isSelected = selectedEnvironment == env;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: ChoiceChip(
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(context.tr(env)),
                    ),
                    selected: isSelected,
                    onSelected: (_) => onEnvironmentChanged(env),
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primary : null,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 11,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Pricing Configuration
          Text(
            context.tr('Pricing (Per Hour)'),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: pricePerHourController,
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? context.tr('Required') : null,
                  decoration: InputDecoration(
                    labelText: context.tr('Standard Fee (₹) *'),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: weekendPriceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.tr('Weekend Fee (₹)'),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
