import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_chip_tone.dart';

/// Soft status pill — same radii as module chrome.
class TrackerStatusChip extends StatelessWidget {
  const TrackerStatusChip({
    super.key,
    required this.label,
    this.tone = TrackerChipTone.neutral,
    this.icon,
  });

  final String label;
  final TrackerChipTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      TrackerChipTone.success => (
        TrackerColors.successSoft,
        TrackerColors.success,
      ),
      TrackerChipTone.warning => (
        TrackerColors.warningSoft,
        TrackerColors.warning,
      ),
      TrackerChipTone.danger => (
        TrackerColors.dangerSoft,
        TrackerColors.danger,
      ),
      TrackerChipTone.info => (TrackerColors.infoSoft, TrackerColors.info),
      TrackerChipTone.accent => (
        TrackerColors.accentSoft,
        TrackerColors.accent,
      ),
      TrackerChipTone.neutral => (
        TrackerColors.primarySoft,
        TrackerColors.primary,
      ),
    };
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
}
