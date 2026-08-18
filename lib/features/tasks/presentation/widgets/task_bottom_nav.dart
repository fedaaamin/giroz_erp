import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class TaskBottomNav extends StatelessWidget {
  const TaskBottomNav({
    super.key,
    required this.index,
    required this.onChanged,
  });

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    final items = <(IconData, IconData, String)>[
      (
        Icons.view_list_outlined,
        Icons.view_list_rounded,
        isAr ? 'كل المهام' : 'All Tasks',
      ),
      (
        Icons.view_kanban_outlined,
        Icons.view_kanban_rounded,
        isAr ? 'كانبان' : 'Kanban',
      ),
      (
        Icons.calendar_today_outlined,
        Icons.calendar_today_rounded,
        isAr ? 'التقويم' : 'Calendar',
      ),
      (
        Icons.dashboard_outlined,
        Icons.dashboard_rounded,
        AppLocalizations.of(context).dashboard,
      ),
    ];

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Material(
          color: isDark
              ? scheme.surface.withValues(alpha: 0.82)
              : AppColors.glassLight,
          elevation: 0,
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: isDark
                      ? scheme.outlineVariant.withValues(alpha: 0.28)
                      : AppColors.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF004AC6).withValues(alpha: 0.05),
                  blurRadius: 24,
                  offset: const Offset(0, -8),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 68,
                child: Row(
                  children: List.generate(items.length, (i) {
                    final selected = i == index;
                    final color = selected
                        ? AppColors.secondary
                        : scheme.onSurfaceVariant.withValues(alpha: 0.55);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 6,
                        ),
                        child: InkWell(
                          onTap: () => onChanged(i),
                          borderRadius: BorderRadius.circular(18),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            decoration: BoxDecoration(
                              color: selected
                                  ? (isDark
                                      ? AppColors.secondary
                                          .withValues(alpha: 0.2)
                                      : AppColors.secondary
                                          .withValues(alpha: 0.1))
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                if (selected)
                                  Positioned(
                                    top: 2,
                                    child: Container(
                                      width: 22,
                                      height: 3,
                                      decoration: BoxDecoration(
                                        color: AppColors.secondary,
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                  ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      selected ? items[i].$2 : items[i].$1,
                                      size: 22,
                                      color: color,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      items[i].$3,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10,
                                        height: 1.1,
                                        letterSpacing: 0.2,
                                        fontWeight: selected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: color,
                                      ),
                                    ),
                                  ],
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
        ),
      ),
    );
  }
}
