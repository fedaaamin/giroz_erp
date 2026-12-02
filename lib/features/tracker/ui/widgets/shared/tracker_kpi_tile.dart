import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';

/// Icon + value + label tile — HR metric wash by default.
class TrackerKpiTile extends StatelessWidget {
  const TrackerKpiTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.color,
    this.soft = true,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? color;
  final bool soft;

  @override
  Widget build(BuildContext context) {
    final tone = color ?? AppColors.secondary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return TrackerCard(
      soft: soft,
      accent: tone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrackerUi.iconBubble(icon: icon, color: tone),
          const SizedBox(height: 14),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isDark ? scheme.onSurface : AppColors.onSurface,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDark
                  ? scheme.onSurfaceVariant
                  : AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
