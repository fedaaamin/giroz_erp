import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/navigation/app_page_route.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/crm/domain/usecases/crm_usecases.dart';
import 'package:giroz_erp/features/dashboard/domain/entities/dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/presentation/pages/favorite_dashboard_page.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/detailed_favorite_widgets.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/widget_menu_bottom_sheet.dart';
import 'package:giroz_erp/features/settings/presentation/cubits/preferences_cubit.dart';
import 'package:giroz_erp/features/settings/presentation/cubits/preferences_state.dart';
import 'package:giroz_erp/features/settings/domain/dashboard_widget_type.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class FavoriteDashboardSection extends StatefulWidget {
  const FavoriteDashboardSection({super.key, required this.metrics});

  final DashboardMetrics metrics;

  @override
  State<FavoriteDashboardSection> createState() =>
      _FavoriteDashboardSectionState();
}

class _FavoriteDashboardSectionState extends State<FavoriteDashboardSection> {
  CrmAnalytics? _crmAnalytics;
  bool _loadingCrm = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncCrm();
    });
  }

  Future<void> _syncCrm({bool forceReload = false}) async {
    if (!mounted) return;
    final selected = context.read<PreferencesCubit>().state.favoriteWidgets;
    final needsCrm = selected.any((e) => e.needsCrmAnalytics);
    if (!needsCrm) {
      if (_crmAnalytics != null || _loadingCrm) {
        setState(() {
          _crmAnalytics = null;
          _loadingCrm = false;
        });
      }
      return;
    }
    if ((_crmAnalytics != null && !forceReload) || _loadingCrm) return;
    setState(() => _loadingCrm = true);
    try {
      final analytics = await sl<GetCrmAnalytics>()();
      if (!mounted) return;
      setState(() {
        _crmAnalytics = analytics;
        _loadingCrm = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingCrm = false);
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
        builder: (_) => FavoriteDashboardPage(metrics: widget.metrics),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocListener<PreferencesCubit, PreferencesState>(
      listenWhen: (prev, next) => prev.favoriteWidgets != next.favoriteWidgets,
      listener: (context, state) => _syncCrm(),
      child: BlocBuilder<PreferencesCubit, PreferencesState>(
        buildWhen: (prev, next) =>
            prev.favoriteWidgets != next.favoriteWidgets,
        builder: (context, prefs) {
          final selected = prefs.favoriteWidgets;
          final visible =
              selected.take(DashboardWidgetType.maxVisibleOnHome).toList();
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
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            letterSpacing: -0.3,
                          ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        hasMore ? _openFullDashboard() : _openMenu(context),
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
              else if (_loadingCrm &&
                  visible.any((e) => e.needsCrmAnalytics) &&
                  _crmAnalytics == null)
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
      ),
    );
  }
}
