import 'package:flutter/material.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/presentation/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/dashboard/domain/module_deep_link.dart';
import 'package:giroz_erp/features/hr/presentation/pages/attendance_page.dart';
import 'package:giroz_erp/features/hr/presentation/pages/employees_page.dart';
import 'package:giroz_erp/features/hr/presentation/pages/hr_dashboard_page.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_bottom_nav.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/hr_requests/presentation/pages/hr_requests_page.dart';
import 'package:giroz_erp/features/kpi/presentation/pages/kpi_dashboard_page.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final index = _index.clamp(0, 4);

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: IndexedStack(
          index: index,
          children: [
            Column(
              children: [
                HrModuleAppBar(
                  onHome: widget.onBack,
                  title: l10n.hrOverview,
                  searchActive: _searchActive,
                  onSearch: _openSearch,
                  onAvatar: _openAvatar,
                ),
                Expanded(
                  child: const HrDashboardPage(),
                ),
              ],
            ),
            _HrTabShell(
              onHome: widget.onBack,
              title: l10n.employees,
              onAvatar: _openAvatar,
              child: const EmployeesPage(),
            ),
            AttendanceTabView(
              onHome: widget.onBack,
              onAvatar: _openAvatar,
            ),
            KpiDashboardPage(onHome: widget.onBack),
            HrRequestsPage(
              onHome: widget.onBack,
              onAvatar: _openAvatar,
            ),
          ],
        ),
        bottomNavigationBar: HrBottomNav(
          index: index,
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
    this.onSearch,
    this.onAvatar,
  });

  final String title;
  final Widget child;
  final VoidCallback? onHome;
  final VoidCallback? onSearch;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HrModuleAppBar(
          onHome: onHome,
          title: title,
          onSearch: onSearch,
          onAvatar: onAvatar,
        ),
        Expanded(child: child),
      ],
    );
  }
}
