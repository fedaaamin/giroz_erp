import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/presentation/config/hr_module_config.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/nav/hr_nav_tokens.dart';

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
                      child: _SideNavItem(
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
                      child: _CenterFabItem(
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

class _SideNavItem extends StatelessWidget {
  const _SideNavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? HrNavTokens.active : HrNavTokens.inactive;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              height: 1.1,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterFabItem extends StatelessWidget {
  const _CenterFabItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final labelColor = selected ? HrNavTokens.active : HrNavTokens.inactive;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: HrNavTokens.fabSize,
              height: HrNavTokens.fabSize,
              decoration: BoxDecoration(
                color: HrNavTokens.fab,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: HrNavTokens.fab.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: selected
                    ? Border.all(color: Colors.white, width: 3)
                    : null,
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                height: 1.1,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: labelColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
