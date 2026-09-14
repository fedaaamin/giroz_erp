import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_state.dart';
import 'package:giroz_erp/features/hr/presentation/pages/attendance_page.dart';
import 'package:giroz_erp/features/hr_requests/presentation/pages/hr_requests_page.dart';
import 'package:giroz_erp/features/profile/presentation/pages/profile_page.dart';
import 'package:giroz_erp/features/tasks/presentation/pages/task_management_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Self-service shell for employee accounts.
class EmployeeShellPage extends StatefulWidget {
  const EmployeeShellPage({super.key});

  @override
  State<EmployeeShellPage> createState() => _EmployeeShellPageState();
}

class _EmployeeShellPageState extends State<EmployeeShellPage> {
  int _index = 0;
  bool _exitDialogOpen = false;

  void _goHome() => setState(() => _index = 0);

  Future<void> _confirmExit() async {
    if (_exitDialogOpen) return;
    _exitDialogOpen = true;
    final l10n = AppLocalizations.of(context);
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.exitConfirmTitle),
        content: Text(l10n.exitConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.exitConfirmTitle),
          ),
        ],
      ),
    );
    _exitDialogOpen = false;
    if (shouldExit == true) await SystemNavigator.pop();
  }

  Future<void> _onSystemBack() async {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    if (_index != 0) {
      _goHome();
      return;
    }
    await _confirmExit();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _onSystemBack();
      },
      child: AppScaffoldBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: IndexedStack(
            index: _index,
            children: [
              _EmployeeHomeTab(
                onOpenTab: (i) => setState(() => _index = i),
              ),
              TaskManagementPage(onHome: _goHome),
              const AttendancePage(),
              HrRequestsPage(onHome: _goHome, showAppBar: true),
              const ProfilePage(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: l10n.home,
              ),
              NavigationDestination(
                icon: const Icon(Icons.task_alt_outlined),
                selectedIcon: const Icon(Icons.task_alt_rounded),
                label: l10n.tasks,
              ),
              NavigationDestination(
                icon: const Icon(Icons.fingerprint_outlined),
                selectedIcon: const Icon(Icons.fingerprint),
                label: l10n.attendance,
              ),
              NavigationDestination(
                icon: const Icon(Icons.request_page_outlined),
                selectedIcon: const Icon(Icons.request_page_rounded),
                label: l10n.employeeRequests,
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const Icon(Icons.person_rounded),
                label: l10n.profile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmployeeHomeTab extends StatelessWidget {
  const _EmployeeHomeTab({required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final auth = context.watch<AuthCubit>().state;
    final user = auth is AuthSuccess ? auth.user : null;
    final name = user?.displayName ?? l10n.employee;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Text(
            l10n.employeePortal,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.hiUser(name),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          if (user != null) ...[
            const SizedBox(height: 6),
            Text(
              user.primaryEmail,
              style: TextStyle(
                fontSize: 13,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 20),
          _QuickTile(
            icon: Icons.task_alt_rounded,
            title: l10n.tasks,
            subtitle: l10n.employeeHomeTasksHint,
            onTap: () => onOpenTab(1),
          ),
          const SizedBox(height: 12),
          _QuickTile(
            icon: Icons.fingerprint,
            title: l10n.attendance,
            subtitle: l10n.employeeHomeAttendanceHint,
            onTap: () => onOpenTab(2),
          ),
          const SizedBox(height: 12),
          _QuickTile(
            icon: Icons.request_page_rounded,
            title: l10n.employeeRequests,
            subtitle: l10n.employeeHomeRequestsHint,
            onTap: () => onOpenTab(3),
          ),
          const SizedBox(height: 12),
          _QuickTile(
            icon: Icons.person_rounded,
            title: l10n.profile,
            subtitle: l10n.employeeHomeProfileHint,
            onTap: () => onOpenTab(4),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark ? scheme.surfaceContainerLow : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.secondary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
