import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_module_bottom_nav.dart';
import 'package:giroz_erp/core/widgets/app_module_nav_tab.dart';
import 'package:giroz_erp/features/hr/ui/config/hr_module_config.dart';

/// HR module bottom nav — same floating pill chrome, green accent.
class HrBottomNav extends StatelessWidget {
  const HrBottomNav({
    super.key,
    required this.index,
    required this.tabs,
    required this.onChanged,
    this.style = HrBottomNavStyle.expandIcons,
  });

  final int index;
  final List<HrTabSpec> tabs;
  final ValueChanged<int> onChanged;

  /// Kept for call-site compat; both styles use shared pill nav.
  final HrBottomNavStyle style;

  @override
  Widget build(BuildContext context) {
    return AppModuleBottomNav(
      selectedId: index,
      accent: AppColors.accentGreen,
      onChanged: onChanged,
      tabs: [
        for (var i = 0; i < tabs.length; i++)
          AppModuleNavTab(
            id: i,
            icon: tabs[i].icon,
            selectedIcon: tabs[i].selectedIcon,
            label: tabs[i].label,
          ),
      ],
    );
  }
}

enum HrBottomNavStyle {
  labeledFab,
  expandIcons,
}
