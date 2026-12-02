import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_section_title.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/sold_today_line_card.dart';

/// Products the rep sold today with quantity and amount.
class RepSoldSection extends StatelessWidget {
  const RepSoldSection({super.key, required this.sold});

  final List<SoldLine> sold;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final total = sold.fold<double>(0, (sum, line) => sum + line.amount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ManagerSectionTitle(l10n.soldToday),
        const SizedBox(height: 8),
        if (sold.isEmpty)
          Text('—', style: TextStyle(color: TrackerColors.textMuted))
        else
          ManagerCard(
            child: Column(
              children: [
                for (var index = 0; index < sold.length; index++) ...[
                  if (index > 0) ...[
                    const SizedBox(height: 10),
                    Divider(
                      height: 1,
                      color: isDark
                          ? scheme.outlineVariant.withValues(alpha: 0.35)
                          : AppColors.outlineVariant.withValues(alpha: 0.7),
                    ),
                    const SizedBox(height: 10),
                  ],
                  SoldTodayLineCard(line: sold[index], isAr: l10n.isAr),
                ],
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(
                      alpha: isDark ? 0.16 : 0.08,
                    ),
                    borderRadius: BorderRadius.circular(TrackerUi.radiusSm),
                  ),
                  child: Row(
                    children: [
                      Text(
                        l10n.totalValue,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: isDark
                              ? scheme.onSurfaceVariant
                              : AppColors.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        Money.format(total),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
