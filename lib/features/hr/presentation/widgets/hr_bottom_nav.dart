import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/presentation/config/hr_module_config.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/nav/hr_labeled_fab_bar.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/nav/hr_manager_expand_bar.dart';

enum HrBottomNavStyle {
  /// Labels + raised circle FAB (employee).
  labeledFab,

  /// Selected tab expands with name; others shrink to small icon (manager).
  expandIcons,
}

/// Bottom nav: employee = labels+FAB; manager = expand selected tab.
class HrBottomNav extends StatelessWidget {
  const HrBottomNav({
    super.key,
    required this.index,
    required this.tabs,
    required this.onChanged,
    this.style = HrBottomNavStyle.labeledFab,
  });

  final int index;
  final List<HrTabSpec> tabs;
  final ValueChanged<int> onChanged;
  final HrBottomNavStyle style;

  @override
  Widget build(BuildContext context) {
    if (style == HrBottomNavStyle.expandIcons) {
      return HrManagerExpandBar(
        index: index,
        tabs: tabs,
        onChanged: onChanged,
      );
    }
    return HrLabeledFabBar(
      index: index,
      tabs: tabs,
      onChanged: onChanged,
    );
  }
}
