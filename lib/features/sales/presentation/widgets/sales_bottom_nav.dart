import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class SalesBottomNav extends StatelessWidget {
  const SalesBottomNav({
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
      (Icons.request_quote_outlined, l10n.quotes),
      (Icons.shopping_bag_outlined, l10n.orders),
      (Icons.local_shipping_outlined, l10n.logistics),
      (Icons.assignment_return_outlined, l10n.returns),
    ];

    return Material(
      color: isDark
          ? scheme.surface.withValues(alpha: 0.92)
          : Colors.white.withValues(alpha: 0.85),
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark
                  ? scheme.outlineVariant.withValues(alpha: 0.35)
                  : AppColors.outlineVariant.withValues(alpha: 0.5),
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
            height: 64,
            child: Row(
              children: List.generate(items.length, (i) {
                final selected = i == index;
                final color = selected
                    ? AppColors.secondary
                    : scheme.onSurfaceVariant.withValues(alpha: 0.65);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: 6,
                    ),
                    child: InkWell(
                      onTap: () => onChanged(i),
                      borderRadius: BorderRadius.circular(20),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        decoration: BoxDecoration(
                          color: selected
                              ? (isDark
                                  ? AppColors.secondary.withValues(alpha: 0.22)
                                  : const Color(0xFF004AC6)
                                      .withValues(alpha: 0.10))
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(items[i].$1, size: 20, color: color),
                            const SizedBox(height: 2),
                            Text(
                              items[i].$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                height: 1.1,
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      ),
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
