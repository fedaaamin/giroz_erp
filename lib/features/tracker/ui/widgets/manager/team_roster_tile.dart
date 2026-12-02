import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/manager_display_helpers.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

class TeamRosterTile extends StatelessWidget {
  const TeamRosterTile({
    super.key,
    required this.position,
    required this.onTap,
  });

  final RepPosition position;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final status = repStatusLabel(l10n, position.status);
    final updatedAt = AppFormat.time(position.updatedAt);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    // Own Material so sheet glass DecoratedBox does not hide ListTile ink.
    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        onTap: onTap,
        leading: TrackerUi.iconBubble(
          icon: Icons.person_rounded,
          color: repStatusColor(position.status),
        ),
        title: Text(
          l10n.isAr ? position.name : position.nameEn,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: isDark ? scheme.onSurface : AppColors.onSurface,
          ),
        ),
        subtitle: Text(
          '$status · ${l10n.lastUpdated} $updatedAt',
          style: TextStyle(
            color: isDark
                ? scheme.onSurfaceVariant
                : AppColors.onSurfaceVariant,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: isDark
              ? scheme.onSurfaceVariant
              : AppColors.onSurfaceVariant,
        ),
      ),
    );
  }
}
