import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';

/// Full-width row card that opens another tracker screen.
class MoreLinkTile extends StatelessWidget {
  const MoreLinkTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return TrackerCard(
      soft: false,
      onTap: onTap,
      child: Row(
        children: [
          TrackerUi.iconBubble(icon: icon, color: AppColors.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: isDark ? scheme.onSurface : AppColors.onSurface,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: isDark
                ? scheme.onSurfaceVariant
                : AppColors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
