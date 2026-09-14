import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/config/hr_module_config.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/nav/hr_nav_tokens.dart';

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
                          child: _ExpandNavItem(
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

class _ExpandNavItem extends StatelessWidget {
  const _ExpandNavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  static const _anim = Duration(milliseconds: 380);
  static const _curve = Curves.easeInOutCubic;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: _anim,
        curve: _curve,
        height: 44,
        width: double.infinity,
        clipBehavior: Clip.hardEdge,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: selected ? 10 : 0),
        decoration: BoxDecoration(
          color: selected ? HrNavTokens.pillBg : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.secondary.withValues(alpha: 0.10),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: selected
            ? Row(
                children: [
                  Icon(icon, size: 20, color: HrNavTokens.active),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                ],
              )
            : Icon(
                icon,
                size: 20,
                color: HrNavTokens.inactive,
              ),
      ),
    );
  }
}
