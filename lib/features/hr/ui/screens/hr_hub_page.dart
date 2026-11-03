import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/routing/app_tab_switcher.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/auth/data/models/user_role.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/dashboard/data/models/module_deep_link.dart';
import 'package:giroz_erp/features/hr/ui/config/hr_module_config.dart';
import 'package:giroz_erp/features/hr/ui/screens/hr_dashboard_page.dart';
import 'package:giroz_erp/features/hr/ui/screens/my_profile_dashboard_page.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_bottom_nav.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrHubPage extends StatefulWidget {
  const HrHubPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<HrHubPage> createState() => _HrHubPageState();
}

class _HrHubPageState extends State<HrHubPage> {
  late int _index;
  bool _searchActive = false;

  @override
  void initState() {
    super.initState();
    _index = ModuleDeepLink.consumeHr().clamp(0, 5);
  }

  Future<void> _openSearch() async {
    final applied = await showHrSearchFilterModal(context);
    if (!mounted) return;
    setState(() => _searchActive = applied);
  }

  void _openAvatar() {
    Navigator.of(context).push(
      AppPageRoute<void>(builder: (_) => const ProfilePage()),
    );
  }

  void _openProfileDashboard() {
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => const MyProfileDashboardPage(),
      ),
    );
  }

  UserRole _roleOf(AuthState state) {
    if (state is AuthSuccess) return state.user.role;
    return UserRole.employee;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = context.watch<AuthCubit>().state;
    final claims = context.watch<ClaimsCubit>().state;
    final role = _roleOf(authState);
    final tabs = HrModuleConfig.tabsFor(role, l10n, claims);
    if (tabs.isEmpty) {
      return AppScaffoldBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(child: Text(l10n.noResults)),
        ),
      );
    }
    final index = _index.clamp(0, tabs.length - 1);
    if (index != _index) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _index = index);
      });
    }

    final tab = tabs[index];
    final Widget body;
    if (tab.id == HrTabId.overview) {
      body = Column(
        children: [
          HrModuleAppBar(
            onHome: widget.onBack,
            title: l10n.dashboard,
            searchActive: _searchActive,
            onSearch: role.isManager ? _openSearch : null,
            onAvatar: _openAvatar,
          ),
          Expanded(
            child: tab.builder(
              onHome: widget.onBack,
              onAvatar: _openAvatar,
            ),
          ),
        ],
      );
    } else if (tab.id == HrTabId.attendance ||
        tab.id == HrTabId.payroll ||
        tab.id == HrTabId.kpi ||
        tab.id == HrTabId.payslips ||
        tab.id == HrTabId.myRequests ||
        tab.id == HrTabId.leaveRequests) {
      body = tab.builder(
        onHome: widget.onBack,
        onAvatar: _openAvatar,
      );
    } else {
      body = _HrTabShell(
        onHome: widget.onBack,
        title: tab.label,
        onAvatar: _openAvatar,
        onDashboard: tab.id == HrTabId.employees ? _openProfileDashboard : null,
        child: tab.builder(
          onHome: widget.onBack,
          onAvatar: _openAvatar,
        ),
      );
    }

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        // Build only active tab — IndexedStack was booting every tab's
        // BlocProviders/API loads at once (401 → logout storm).
        body: AppTabSwitcher(
          child: KeyedSubtree(
            key: ValueKey(tab.id),
            child: body,
          ),
        ),
        bottomNavigationBar: HrBottomNav(
          index: index,
          tabs: tabs,
          style: role.isManager
              ? HrBottomNavStyle.expandIcons
              : HrBottomNavStyle.labeledFab,
          onChanged: (i) => setState(() => _index = i),
        ),
      ),
    );
  }
}

class _HrTabShell extends StatelessWidget {
  const _HrTabShell({
    required this.title,
    required this.child,
    this.onHome,
    this.onAvatar,
    this.onDashboard,
  });

  final String title;
  final Widget child;
  final VoidCallback? onHome;
  final VoidCallback? onAvatar;
  final VoidCallback? onDashboard;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HrModuleAppBar(
          onHome: onHome,
          title: title,
          onAvatar: onAvatar,
          onDashboard: onDashboard,
        ),
        Expanded(child: child),
      ],
    );
  }
}
