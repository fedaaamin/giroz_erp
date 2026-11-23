import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/features/dashboard/logic/cubit/dashboard_cubit.dart';
import 'package:giroz_erp/features/dashboard/logic/cubit/dashboard_state.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/dashboard_header.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/dashboard_modules_grid.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/dashboard_quick_actions.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/favorite_dashboard_section.dart';
import 'package:giroz_erp/features/profile/ui/screens/profile_page.dart';
import 'package:giroz_erp/features/settings/logic/cubit/preferences_cubit.dart';
import 'package:giroz_erp/features/settings/logic/cubit/preferences_state.dart';
import 'package:giroz_erp/features/settings/ui/screens/settings_page.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.onOpenModule});

  /// CRM=4, Sales=1, HR=2, Task Manager=3 (matches HomeShell indices).
  /// Optional [tab] deep-links into that module's bottom nav.
  final void Function(int moduleIndex, {int tab}) onOpenModule;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DashboardCubit>()..load(),
      child: DashboardView(onOpenModule: onOpenModule),
    );
  }
}

class DashboardView extends StatefulWidget {
  const DashboardView({super.key, required this.onOpenModule});

  final void Function(int moduleIndex, {int tab}) onOpenModule;

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  int _favoritesReloadToken = 0;

  Future<void> _refreshDashboard() async {
    await Future.wait([
      context.read<DashboardCubit>().load(),
      context.read<CompanyConfigCubit>().load(),
      context.read<ClaimsCubit>().load(),
    ]);
    if (!mounted) return;
    setState(() => _favoritesReloadToken++);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: BlocListener<AuthCubit, AuthState>(
            listenWhen: (prev, next) {
              final prevId = prev is AuthSuccess ? prev.companyId : '';
              final nextId = next is AuthSuccess ? next.companyId : '';
              return prevId != nextId && nextId.isNotEmpty;
            },
            listener: (context, state) => _refreshDashboard(),
            child: BlocBuilder<DashboardCubit, DashboardState>(
              builder: (context, state) {
                if (state.isLoading && state.metrics == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.metrics == null) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.errorMessage ?? l10n.errorGeneric),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () =>
                              context.read<DashboardCubit>().load(),
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  );
                }

                final metrics = state.metrics!;
                final auth = context.watch<AuthCubit>().state;
                final companyId = auth is AuthSuccess ? auth.companyId : '';
                final userName = auth is AuthSuccess
                    ? auth.user.displayName.trim()
                    : '';
                final greetingName = userName.isNotEmpty
                    ? userName
                    : (metrics.userName.trim().isNotEmpty
                          ? metrics.userName.trim()
                          : l10n.employee);
                return AppPullRefresh(
                  onRefresh: _refreshDashboard,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      DashboardHeader(
                        name: greetingName,
                        onSettings: () {
                          Navigator.of(context).push(
                            AppPageRoute<void>(
                              builder: (_) => const SettingsPage(),
                            ),
                          );
                        },
                        onNotifications: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.notifications)),
                          );
                        },
                        onAvatar: () {
                          Navigator.of(context).push(
                            AppPageRoute<void>(
                              builder: (_) => const ProfilePage(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.quickActions.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      BlocBuilder<PreferencesCubit, PreferencesState>(
                        builder: (context, prefs) {
                          return DashboardQuickActionsRow(
                            enabled: prefs.enabledQuickActions,
                            onOpenModule: widget.onOpenModule,
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.mainModules,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      DashboardModulesGrid(
                        onOpenModule: (i) => widget.onOpenModule(i),
                      ),
                      const SizedBox(height: 24),
                      FavoriteDashboardSection(
                        metrics: metrics,
                        companyId: companyId,
                        reloadToken: _favoritesReloadToken,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
