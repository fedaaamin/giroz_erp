import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/config/hr_module_config.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/nav/hr_center_fab_item.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/nav/hr_nav_tokens.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/nav/hr_side_nav_item.dart';

class HrLabeledFabBar extends StatelessWidget {
  const HrLabeledFabBar({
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
    final center = tabs.length.isOdd ? tabs.length ~/ 2 : -1;

    return Material(
      color: Colors.transparent,
      child: ColoredBox(
        color: isDark ? scheme.surface : Colors.white,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: HrNavTokens.barHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Row(
                  children: List.generate(tabs.length, (i) {
                    final tab = tabs[i];
                    final selected = i == index;
                    final isCenter = i == center;
                    if (isCenter) {
                      return const Expanded(child: SizedBox.shrink());
                    }
                    return Expanded(
                      child: HrSideNavItem(
                        label: tab.label,
                        icon: selected ? tab.selectedIcon : tab.icon,
                        selected: selected,
                        onTap: () => onChanged(i),
                      ),
                    );
                  }),
                ),
                if (center >= 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: -22,
                    bottom: 0,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: HrCenterFabItem(
                        label: tabs[center].label,
                        icon: index == center
                            ? tabs[center].selectedIcon
                            : tabs[center].icon,
                        selected: index == center,
                        onTap: () => onChanged(center),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
