import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/presentation/config/hr_module_config.dart';

/// Bottom nav like design: 5 slots, raised center FAB item, clear labels.
class HrBottomNav extends StatelessWidget {
  const HrBottomNav({
    super.key,
    required this.index,
    required this.tabs,
    required this.onChanged,
  });

  final int index;
  final List<HrTabSpec> tabs;
  final ValueChanged<int> onChanged;

  static const _active = Color(0xFF0058BE);
  static const _inactive = Color(0xFF9AA3AF);
  static const _fab = Color(0xFF5BA8F5);
  static const _barHeight = 64.0;
  static const _fabSize = 52.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final center = tabs.length.isOdd ? tabs.length ~/ 2 : -1;

    return Material(
      color: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // // Space so raised FAB is not clipped by body.
          // const SizedBox(height: 22),
          ColoredBox(
            color: isDark ? scheme.surface : Colors.white,
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: _barHeight,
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
        ],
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
    final color = selected ? HrBottomNav._active : HrBottomNav._inactive;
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
    final labelColor =
        selected ? HrBottomNav._active : HrBottomNav._inactive;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: HrBottomNav._fabSize,
              height: HrBottomNav._fabSize,
              decoration: BoxDecoration(
                color: HrBottomNav._fab,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: HrBottomNav._fab.withValues(alpha: 0.35),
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
