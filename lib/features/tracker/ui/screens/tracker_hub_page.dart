import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/routing/app_tab_switcher.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/auth/data/models/user_role.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/dashboard/data/models/module_deep_link.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_session_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/config/tracker_module_config.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_hub_scope.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/new_customer_page.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/hub/tracker_employee_error_listener.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/hub/tracker_employee_providers.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_notification_bell.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_bottom_nav.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_connection_banner.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_notification_bell.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_tab_shell.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class TrackerHubPage extends StatefulWidget {
  const TrackerHubPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<TrackerHubPage> createState() => _TrackerHubPageState();
}

class _TrackerHubPageState extends State<TrackerHubPage> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = ModuleDeepLink.consumeTracker().clamp(0, 4);
  }

  UserRole _roleOf(AuthState state) {
    if (state is AuthSuccess) return state.user.role;
    return UserRole.employee;
  }

  /// Ported field-force widgets read theme and locale from these statics.
  void _syncTrackerStyle() {
    TrackerColors.dark = Theme.of(context).brightness == Brightness.dark;
    Intl.defaultLocale = Localizations.localeOf(context).languageCode;
  }

  /// A salesman can only open Home and More until the day is started.
  bool _isTabAllowed(BuildContext shellContext, TrackerTabId tabId) {
    final dayStarted = shellContext
        .read<TrackerSessionCubit>()
        .state
        .dayStarted;
    if (dayStarted) return true;
    return tabId == TrackerTabId.home || tabId == TrackerTabId.more;
  }

  void _changeTab(
    BuildContext shellContext,
    List<TrackerTabSpec> tabs,
    int index,
    bool isEmployee,
  ) {
    if (isEmployee && !_isTabAllowed(shellContext, tabs[index].id)) {
      shellContext.showError(TrackerL10n.of(shellContext).mustConfirmStock);
      return;
    }
    setState(() => _index = index);
  }

  void _selectTabById(
    BuildContext shellContext,
    List<TrackerTabSpec> tabs,
    TrackerTabId tabId,
  ) {
    final index = tabs.indexWhere((tab) => tab.id == tabId);
    if (index < 0) return;
    _changeTab(shellContext, tabs, index, true);
  }

  void _openProfile() {
    Navigator.of(
      context,
    ).push(AppPageRoute<void>(builder: (_) => const ProfilePage()));
  }

  /// Route tab: add-customer. All employee tabs: notification bell.
  List<Widget> _actionsFor(
    BuildContext shellContext,
    bool isEmployee,
    TrackerTabId tabId,
  ) {
    if (!isEmployee) return const [ManagerNotificationBell()];
    return [
      if (tabId == TrackerTabId.route)
        IconButton(
          tooltip: 'Add customer',
          onPressed: () => TrackerNavigator.push(
            shellContext,
            const NewCustomerPage(),
          ),
          icon: const Icon(
            Icons.person_add_alt_1_rounded,
            color: AppColors.secondary,
          ),
        ),
      const TrackerNotificationBell(),
    ];
  }

  Widget _buildShell(
    BuildContext shellContext,
    List<TrackerTabSpec> tabs,
    bool isEmployee,
  ) {
    final index = _index.clamp(0, tabs.length - 1);
    final tab = tabs[index];
    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: TrackerTabShell(
          title: tab.label,
          onHome: widget.onBack,
          onAvatar: _openProfile,
          actions: _actionsFor(shellContext, isEmployee, tab.id),
          child: Column(
            children: [
              if (isEmployee) const TrackerConnectionBanner(),
              Expanded(
                child: AppTabSwitcher(
                  child: KeyedSubtree(
                    key: ValueKey(tab.id),
                    child: tab.builder(),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: TrackerBottomNav(
          index: index,
          tabs: tabs,
          onChanged: (i) => _changeTab(shellContext, tabs, i, isEmployee),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final role = _roleOf(context.watch<AuthCubit>().state);
    final tabs = TrackerModuleConfig.tabsFor(role, l10n);
    _syncTrackerStyle();
    if (role.isManager) {
      return _buildShell(context, tabs, false);
    }
    return TrackerEmployeeProviders(
      child: TrackerEmployeeErrorListener(
        child: Builder(
          builder: (shellContext) => TrackerHubScope(
            selectTab: (tabId) => _selectTabById(shellContext, tabs, tabId),
            child: _buildShell(shellContext, tabs, true),
          ),
        ),
      ),
    );
  }
}
