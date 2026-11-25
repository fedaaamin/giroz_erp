import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskDashboardWidgetCountBar extends StatelessWidget {
  const TaskDashboardWidgetCountBar({
    super.key,
    required this.count,
    required this.canIncrease,
    required this.canDecrease,
    required this.onIncrease,
    required this.onDecrease,
    required this.onReset,
  });

  final int count;
  final bool canIncrease;
  final bool canDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.itemsCount(count),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white70 : AppColors.onSurfaceVariant,
            ),
          ),
        ),
        if (canDecrease) ...[
          IconButton(
            tooltip: l10n.showLess,
            onPressed: onDecrease,
            icon: const Icon(Icons.remove_rounded),
            color: AppColors.secondary,
          ),
          IconButton(
            tooltip: l10n.showLess,
            onPressed: onReset,
            icon: const Icon(Icons.unfold_less_rounded),
            color: AppColors.secondary,
          ),
        ],
        TextButton.icon(
          onPressed: canIncrease ? onIncrease : null,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: Text(l10n.showMore),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.secondary,
          ),
        ),
      ],
    );
  }
}
