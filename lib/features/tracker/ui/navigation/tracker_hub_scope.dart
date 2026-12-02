import 'package:flutter/widgets.dart';
import 'package:giroz_erp/features/tracker/ui/config/tracker_module_config.dart';

/// Lets pages opened above the hub switch the hub's bottom-nav tab.
class TrackerHubScope extends InheritedWidget {
  const TrackerHubScope({
    super.key,
    required this.selectTab,
    required super.child,
  });

  final void Function(TrackerTabId tab) selectTab;

  static TrackerHubScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TrackerHubScope>();
    assert(scope != null, 'TrackerHubScope missing above this context');
    return scope!;
  }

  @override
  bool updateShouldNotify(TrackerHubScope oldWidget) => false;
}
