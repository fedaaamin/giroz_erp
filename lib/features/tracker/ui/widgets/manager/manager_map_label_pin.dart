import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';

/// Name bubble above an icon — HR glass surface (white → #F7FAFF).
class ManagerMapLabelPin extends StatelessWidget {
  const ManagerMapLabelPin({
    super.key,
    required this.label,
    required this.icon,
    required this.iconColor,
    this.iconSize = 32,
    this.labelBackground,
    this.labelColor,
    this.labelBorder,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final double iconSize;
  final Color? labelBackground;
  final Color? labelColor;
  final BoxBorder? labelBorder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final decoration = labelBackground != null
        ? BoxDecoration(
            color: labelBackground,
            borderRadius: BorderRadius.circular(12),
            border: labelBorder,
            boxShadow: TrackerUi.softShadow,
          )
        : TrackerUi.glassCard(
            isDark: isDark,
            scheme: scheme,
            radius: 12,
          ).copyWith(
            border: labelBorder,
          );
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: decoration,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: labelColor ?? TrackerColors.text,
              ),
            ),
          ),
          Icon(icon, color: iconColor, size: iconSize),
        ],
      ),
    );
  }
}
