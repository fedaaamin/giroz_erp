import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/config/hr_module_config.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/nav/hr_expand_nav_item.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/nav/hr_nav_tokens.dart';

class HrManagerExpandBar extends StatelessWidget {
  const HrManagerExpandBar({
    super.key,
    required this.index,
    required this.tabs,
    required this.onChanged,
  });

  final int index;
  final List<HrTabSpec> tabs;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: ColoredBox(
        color: isDark ? scheme.surface : Colors.white,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: HrNavTokens.barHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              child: ClipRect(
                child: Row(
                  children: [
                    for (var i = 0; i < tabs.length; i++)
                      Expanded(
                        flex: index == i ? 3 : 1,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: HrExpandNavItem(
                            label: tabs[i].label,
                            icon: index == i
                                ? tabs[i].selectedIcon
                                : tabs[i].icon,
                            selected: index == i,
                            onTap: () => onChanged(i),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
