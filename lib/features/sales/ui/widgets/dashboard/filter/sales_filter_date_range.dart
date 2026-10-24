import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/filter/sales_filter_date_chip.dart';
import 'package:giroz_erp/features/sales/data/models/dashboard/dashboard_date_preset.dart';

class SalesFilterDateRange extends StatelessWidget {
  const SalesFilterDateRange({
    super.key,
    required this.presets,
    required this.selectedKey,
    required this.allLabel,
    required this.onSelected,
  });

  final List<DashboardDatePreset> presets;
  final String? selectedKey;
  final String allLabel;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        SalesFilterDateChip(
          label: allLabel,
          selected: selectedKey == null || selectedKey!.isEmpty,
          onTap: () => onSelected(null),
        ),
        for (final preset in presets)
          if (preset.key.isNotEmpty)
            SalesFilterDateChip(
              label: preset.label,
              selected: selectedKey == preset.key,
              onTap: () => onSelected(preset.key),
            ),
      ],
    );
  }
}
