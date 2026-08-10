import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class CrmBottomNav extends StatelessWidget {
  const CrmBottomNav({
    super.key,
    required this.index,
    required this.onChanged,
  });

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final items = <(IconData, String)>[
      (Icons.grid_view_rounded, l10n.dashboard),
      (Icons.groups_outlined, l10n.crm),
      (Icons.report_problem_outlined, l10n.crmNavReasons),
      (Icons.dynamic_feed_outlined, l10n.crmNavStages),
      (Icons.confirmation_number_outlined, l10n.crmNavTickets),
      (Icons.rate_review_outlined, l10n.crmNavFeedback),
    ];

    return Material(
      color: isDark
          ? scheme.surface.withValues(alpha: 0.92)
          : Colors.white.withValues(alpha: 0.8),
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark
                  ? scheme.outlineVariant.withValues(alpha: 0.35)
                  : Colors.white.withValues(alpha: 0.4),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 30,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 72,
            child: Row(
              children: List.generate(items.length, (i) {
                final selected = i == index;
                final color = selected
                    ? AppColors.secondary
                    : scheme.onSurfaceVariant.withValues(alpha: 0.6);
                return Expanded(
                  child: InkWell(
                    onTap: () => onChanged(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(items[i].$1, size: 20, color: color),
                        const SizedBox(height: 4),
                        Text(
                          items[i].$2.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9,
                            letterSpacing: -0.2,
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w700,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: selected ? color : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
