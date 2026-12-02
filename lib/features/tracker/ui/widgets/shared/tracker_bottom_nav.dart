import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_module_bottom_nav.dart';
import 'package:giroz_erp/core/widgets/app_module_nav_tab.dart';
import 'package:giroz_erp/features/tracker/ui/config/tracker_module_config.dart';

/// Tracker module bottom nav — same floating pill + green accent as HR.
class TrackerBottomNav extends StatelessWidget {
  const TrackerBottomNav({
    super.key,
    required this.index,
    required this.tabs,
    required this.onChanged,
  });

  final int index;
  final List<TrackerTabSpec> tabs;
  final ValueChanged<int> onChanged;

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
