import 'package:flutter/material.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/dashboard_widget_labels.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/widget_menu_chip.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';

class WidgetMenuCategoryAccordion extends StatelessWidget {
  const WidgetMenuCategoryAccordion({
    super.key,
    required this.title,
    required this.types,
    required this.expanded,
    required this.selected,
    required this.headerTint,
    required this.chipBlue,
    required this.onHeaderTap,
    required this.onToggle,
  });

  final String title;
  final List<DashboardWidgetType> types;
  final bool expanded;
  final Set<DashboardWidgetType> selected;
  final Color headerTint;
  final Color chipBlue;
  final VoidCallback onHeaderTap;
  final ValueChanged<DashboardWidgetType> onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: headerTint,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onHeaderTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.chevron_right_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox(width: double.infinity),
          secondChild: Padding(
            padding: const EdgeInsets.fromLTRB(2, 12, 2, 4),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: types.map((type) {
                final isOn = selected.contains(type);
                return WidgetMenuChip(
                  label: dashboardWidgetLabel(context, type),
                  selected: isOn,
                  chipBlue: chipBlue,
                  isDark: isDark,
                  onTap: () => onToggle(type),
                );
              }).toList(),
            ),
          ),
          crossFadeState:
              expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
        ),
      ],
    );
  }
}
