import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';

/// One sold product row inside the shared sold-today card.
class SoldTodayLineCard extends StatelessWidget {
  const SoldTodayLineCard({
    super.key,
    required this.line,
    required this.isAr,
  });

  final SoldLine line;
  final bool isAr;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        TrackerUi.iconBubble(
          icon: Icons.sell_outlined,
          color: AppColors.secondary,
          size: 40,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                line.label(isAr),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                AppFormat.qty(line.qty),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? scheme.onSurfaceVariant
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Text(
          Money.format(line.amount),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: AppColors.secondary,
          ),
        ),
      ],
    );
  }
}
