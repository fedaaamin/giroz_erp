import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/constants/app_claims.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/crm/data/models/dashboard_crm/crm_analytics.dart';
import 'package:giroz_erp/features/crm/data/repos/crm_repository.dart';
import 'package:giroz_erp/features/dashboard/data/models/dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/ui/screens/favorite_dashboard_page.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/detailed_favorite_widgets.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/widget_menu_bottom_sheet.dart';
import 'package:giroz_erp/features/settings/logic/cubit/preferences_cubit.dart';
import 'package:giroz_erp/features/settings/logic/cubit/preferences_state.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class FavoriteDashboardSection extends StatefulWidget {
  const FavoriteDashboardSection({
    super.key,
    required this.metrics,
    required this.companyId,
    this.reloadToken = 0,
  });

  final DashboardMetrics metrics;
  final String companyId;

  /// Bump on pull-to-refresh so CRM favorites reload for the selected company.
  final int reloadToken;

  @override
  State<FavoriteDashboardSection> createState() =>
      _FavoriteDashboardSectionState();
}

class _FavoriteDashboardSectionState extends State<FavoriteDashboardSection> {
  CrmAnalytics? _crmAnalytics;
  bool _loadingCrm = false;

  /// False until first CRM sync finishes — blocks demo-data flash on startup.
  bool _crmSyncDone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncCrm();
    });
  }

  @override
  void didUpdateWidget(covariant FavoriteDashboardSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final companyChanged = oldWidget.companyId != widget.companyId;
    final refreshRequested = oldWidget.reloadToken != widget.reloadToken;
    if (companyChanged || refreshRequested) {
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

  Future<void> _openMenu(BuildContext context) async {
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

  void _openFullDashboard() {
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => FavoriteDashboardPage(
          metrics: widget.metrics,
          companyId: widget.companyId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocListener<ClaimsCubit, ClaimsState>(
      listenWhen: (prev, next) =>
          prev.claimCodes != next.claimCodes || prev.status != next.status,
      listener: (context, _) => _syncCrm(forceReload: true),
      child: BlocListener<PreferencesCubit, PreferencesState>(
        listenWhen: (prev, next) =>
            prev.favoriteWidgets != next.favoriteWidgets,
        listener: (context, state) => _syncCrm(),
        child: BlocBuilder<ClaimsCubit, ClaimsState>(
          buildWhen: (prev, next) =>
              prev.claimCodes != next.claimCodes || prev.status != next.status,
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
                final visible = selected
                    .take(DashboardWidgetType.maxVisibleOnHome)
                    .toList();
                final hasMore =
                    selected.length > DashboardWidgetType.maxVisibleOnHome;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.favoriteDashboard,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                  letterSpacing: -0.3,
                                ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => hasMore
                              ? _openFullDashboard()
                              : _openMenu(context),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.secondary,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            visualDensity: VisualDensity.compact,
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          child: Text(hasMore ? l10n.showMore : l10n.customize),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (visible.isEmpty)
                      Text(
                        l10n.favoriteWidgetsEmpty,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      )
                    else if (visible.any((e) => e.needsCrmAnalytics) &&
                        _crmAnalytics == null &&
                        (!_crmSyncDone || _loadingCrm))
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else
                      Column(
                        children: [
                          for (var i = 0; i < visible.length; i++) ...[
                            if (i > 0) const SizedBox(height: 14),
                            DetailedFavoriteWidget(
                              type: visible[i],
                              metrics: widget.metrics,
                              crmAnalytics: _crmAnalytics,
                            ),
                          ],
                          if (hasMore) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: _openFullDashboard,
                                child: Text(l10n.showMore),
                              ),
                            ),
                          ],
                        ],
                      ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
