import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';

/// Selectable pill for product categories.
class TrackerCategoryChip extends StatelessWidget {
  const TrackerCategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? TrackerColors.fill : TrackerColors.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? TrackerColors.fill : TrackerColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected
                ? TrackerColors.textOnPrimary
                : TrackerColors.textMuted,
          ),
        ),
      ),
    );
  }
}
