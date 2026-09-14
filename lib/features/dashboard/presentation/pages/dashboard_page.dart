import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:giroz_erp/features/auth/presentation/cubits/auth_state.dart';
import 'package:giroz_erp/features/dashboard/presentation/cubits/dashboard_cubit.dart';
import 'package:giroz_erp/features/dashboard/presentation/cubits/dashboard_state.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/dashboard_modules_grid.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/dashboard_quick_actions.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/favorite_dashboard_section.dart';
import 'package:giroz_erp/features/profile/presentation/pages/profile_page.dart';
import 'package:giroz_erp/features/settings/presentation/cubits/preferences_cubit.dart';
import 'package:giroz_erp/features/settings/presentation/cubits/preferences_state.dart';
import 'package:giroz_erp/features/settings/presentation/pages/settings_page.dart';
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
      child: _DashboardView(onOpenModule: onOpenModule),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView({required this.onOpenModule});

  final void Function(int moduleIndex, {int tab}) onOpenModule;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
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
                        onPressed: () => context.read<DashboardCubit>().load(),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                );
              }

              final metrics = state.metrics!;
              final auth = context.watch<AuthCubit>().state;
              final userName = auth is AuthSuccess
                  ? auth.user.displayName.trim()
                  : '';
              final greetingName = userName.isNotEmpty
                  ? userName
                  : (metrics.userName.trim().isNotEmpty
                      ? metrics.userName.trim()
                      : l10n.employee);
              return RefreshIndicator(
                onRefresh: () => context.read<DashboardCubit>().load(),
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
                          onOpenModule: onOpenModule,
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Text(
                      l10n.mainModules,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 12),
                    DashboardModulesGrid(
                      onOpenModule: (i) => onOpenModule(i),
                    ),
                    const SizedBox(height: 24),
                    FavoriteDashboardSection(metrics: metrics),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
