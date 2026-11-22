import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_module_nav_item.dart';
import 'package:giroz_erp/core/widgets/app_module_nav_tab.dart';

/// Shared floating pill bottom nav (expand selected + module accent).
class AppModuleBottomNav extends StatelessWidget {
  const AppModuleBottomNav({
    super.key,
    required this.selectedId,
    required this.tabs,
    required this.onChanged,
    required this.accent,
  });

  final int selectedId;
  final List<AppModuleNavTab> tabs;
  final ValueChanged<int> onChanged;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (tabs.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerHigh : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark
                  ? scheme.outlineVariant.withValues(alpha: 0.35)
                  : AppColors.outlineVariant.withValues(alpha: 0.55),
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: SizedBox(
            height: 58,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(
                children: [
                  for (final tab in tabs)
                    Expanded(
                      flex: tab.id == selectedId ? 28 : 14,
                      child: AppModuleNavItem(
                        label: tab.label,
                        icon: tab.id == selectedId
                            ? tab.selectedIcon
                            : tab.icon,
                        selected: tab.id == selectedId,
                        accent: accent,
                        onTap: () => onChanged(tab.id),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
