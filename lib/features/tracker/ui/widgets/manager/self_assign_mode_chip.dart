import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';

/// One selectable chip for self-assign mode.
class SelfAssignModeChip extends StatelessWidget {
  const SelfAssignModeChip({
    super.key,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.secondary.withValues(alpha: 0.12)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(TrackerUi.radiusSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(TrackerUi.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(TrackerUi.radiusSm),
            border: Border.all(
              color: selected
                  ? AppColors.secondary
                  : AppColors.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.secondary : AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
