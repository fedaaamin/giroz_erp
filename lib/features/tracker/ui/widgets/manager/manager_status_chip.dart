import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';

enum ManagerChipTone { success, warning, danger, info, neutral }

/// Small pill with a colored label (status, type, counts).
class ManagerStatusChip extends StatelessWidget {
  const ManagerStatusChip({
    super.key,
    required this.label,
    this.tone = ManagerChipTone.neutral,
    this.icon,
  });

  final String label;
  final ManagerChipTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _colorsFor(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(TrackerUi.radiusSm),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: foreground),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }

  (Color, Color) _colorsFor(ManagerChipTone tone) {
    return switch (tone) {
      ManagerChipTone.success => (
        TrackerColors.successSoft,
        TrackerColors.success,
      ),
      ManagerChipTone.warning => (
        TrackerColors.warningSoft,
        TrackerColors.warning,
      ),
      ManagerChipTone.danger => (
        TrackerColors.dangerSoft,
        TrackerColors.danger,
      ),
      ManagerChipTone.info => (TrackerColors.infoSoft, TrackerColors.info),
      ManagerChipTone.neutral => (
        TrackerColors.primarySoft,
        TrackerColors.primary,
      ),
    };
  }
}
