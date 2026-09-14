import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/auth/domain/entities/user_role.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_state.dart';
import 'package:giroz_erp/features/dashboard/domain/entities/module_deep_link.dart';
import 'package:giroz_erp/features/hr/presentation/config/hr_module_config.dart';
import 'package:giroz_erp/features/hr/presentation/pages/hr_dashboard_page.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_bottom_nav.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/profile/presentation/pages/profile_page.dart';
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
    _index = ModuleDeepLink.consumeHr().clamp(0, 4);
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

  UserRole _roleOf(AuthState state) {
    if (state is AuthSuccess) return state.user.role;
    return UserRole.employee;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = context.watch<AuthCubit>().state;
    final role = _roleOf(authState);
    final tabs = HrModuleConfig.tabsFor(role, l10n);
    final index = _index.clamp(0, tabs.length - 1);
    if (index != _index) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _index = index);
      });
    }

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: IndexedStack(
          index: index,
          children: [
            for (final tab in tabs)
              if (tab.id == HrTabId.overview)
                Column(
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
                )
              else if (tab.id == HrTabId.attendance ||
                  tab.id == HrTabId.payroll ||
                  tab.id == HrTabId.kpi ||
                  tab.id == HrTabId.payslips ||
                  tab.id == HrTabId.myRequests)
                tab.builder(
                  onHome: widget.onBack,
                  onAvatar: _openAvatar,
                )
              else
                _HrTabShell(
                  onHome: widget.onBack,
                  title: tab.label,
                  onAvatar: _openAvatar,
                  child: tab.builder(
                    onHome: widget.onBack,
                    onAvatar: _openAvatar,
                  ),
                ),
          ],
        ),
        bottomNavigationBar: HrBottomNav(
          index: index,
          tabs: tabs,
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
  });

  final String title;
  final Widget child;
  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HrModuleAppBar(
          onHome: onHome,
          title: title,
          onAvatar: onAvatar,
        ),
        Expanded(child: child),
      ],
    );
  }
}
