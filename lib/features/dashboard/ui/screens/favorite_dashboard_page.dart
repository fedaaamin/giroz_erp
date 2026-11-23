import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_state.dart';
import 'package:giroz_erp/core/constants/app_claims.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/crm/data/models/dashboard_crm/crm_analytics.dart';
import 'package:giroz_erp/features/crm/data/repos/crm_repository.dart';
import 'package:giroz_erp/features/dashboard/data/models/dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/detailed_favorite_widgets.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/widget_menu_bottom_sheet.dart';
import 'package:giroz_erp/features/settings/logic/cubit/preferences_cubit.dart';
import 'package:giroz_erp/features/settings/logic/cubit/preferences_state.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class FavoriteDashboardPage extends StatefulWidget {
  const FavoriteDashboardPage({
    super.key,
    required this.metrics,
    required this.companyId,
  });

  final DashboardMetrics metrics;
  final String companyId;

  @override
  State<FavoriteDashboardPage> createState() => _FavoriteDashboardPageState();
}

class _FavoriteDashboardPageState extends State<FavoriteDashboardPage> {
  CrmAnalytics? _crmAnalytics;
  bool _loadingCrm = false;

  /// False until first CRM sync finishes — blocks demo-data flash.
  bool _crmSyncDone = false;
  late String _companyId;

  @override
  void initState() {
    super.initState();
    _companyId = widget.companyId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncCrm();
    });
  }

  @override
  void didUpdateWidget(covariant FavoriteDashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.companyId != widget.companyId) {
      _companyId = widget.companyId;
      _syncCrm(forceReload: true);
    }
  }

  Future<void> _syncCrm({bool forceReload = false}) async {
    if (!mounted) return;
    final selected = context.read<PreferencesCubit>().state.favoriteWidgets;
    final needsCrm =
        context.read<ClaimsCubit>().allows(GirozClaim.customerleaddashboard) &&
        selected.any((e) => e.needsCrmAnalytics);
    if (!needsCrm) {
      if (!_crmSyncDone || _crmAnalytics != null || _loadingCrm) {
        setState(() {
          _crmAnalytics = null;
          _loadingCrm = false;
          _crmSyncDone = true;
        });
      }
      return;
    }
    if (!forceReload && (_crmAnalytics != null || _loadingCrm)) return;
    setState(() => _loadingCrm = true);
    try {
      final analytics = await sl<CrmRepository>().getAnalytics();
      if (!mounted) return;
      setState(() {
        _crmAnalytics = analytics;
        _loadingCrm = false;
        _crmSyncDone = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingCrm = false;
        _crmSyncDone = true;
      });
    }
  }

  Future<void> _openMenu() async {
    final cubit = context.read<PreferencesCubit>();
    await showWidgetMenuBottomSheet(
      context: context,
      initialSelected: cubit.state.favoriteWidgets,
      onSave: (widgets) async {
        await cubit.setFavoriteWidgets(widgets);
        if (!mounted) return;
        await _syncCrm(forceReload: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.favoriteDashboard),
          actions: [
            TextButton(onPressed: _openMenu, child: Text(l10n.customize)),
          ],
        ),
        body: BlocListener<AuthCubit, AuthState>(
          listenWhen: (prev, next) {
            final prevId = prev is AuthSuccess ? prev.companyId : '';
            final nextId = next is AuthSuccess ? next.companyId : '';
            return prevId != nextId;
          },
          listener: (context, state) {
            final nextId = state is AuthSuccess ? state.companyId : '';
            if (nextId == _companyId) return;
            _companyId = nextId;
            _syncCrm(forceReload: true);
          },
          child: BlocListener<ClaimsCubit, ClaimsState>(
            listenWhen: (prev, next) =>
                prev.claimCodes != next.claimCodes ||
                prev.status != next.status,
            listener: (context, _) => _syncCrm(forceReload: true),
            child: BlocListener<PreferencesCubit, PreferencesState>(
              listenWhen: (prev, next) =>
                  prev.favoriteWidgets != next.favoriteWidgets,
              listener: (context, state) => _syncCrm(),
              child: BlocBuilder<ClaimsCubit, ClaimsState>(
                buildWhen: (prev, next) =>
                    prev.claimCodes != next.claimCodes ||
                    prev.status != next.status,
                builder: (context, claims) {
                  return BlocBuilder<PreferencesCubit, PreferencesState>(
                    buildWhen: (prev, next) =>
                        prev.favoriteWidgets != next.favoriteWidgets,
                    builder: (context, prefs) {
                      final canCrmDashboard = claims.allows(
                        GirozClaim.customerleaddashboard,
                      );
                      final selected = [
                        for (final widgetType in prefs.favoriteWidgets)
                          if (!widgetType.needsCrmAnalytics || canCrmDashboard)
                            widgetType,
                      ];
                      if (selected.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.favoriteWidgetsEmpty,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                FilledButton(
                                  onPressed: _openMenu,
                                  child: Text(l10n.customize),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (selected.any((e) => e.needsCrmAnalytics) &&
                          _crmAnalytics == null &&
                          (!_crmSyncDone || _loadingCrm)) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      return AppPullRefresh(
                        onRefresh: () => _syncCrm(forceReload: true),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          itemCount: selected.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            return DetailedFavoriteWidget(
                              type: selected[index],
                              metrics: widget.metrics,
                              crmAnalytics: _crmAnalytics,
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
