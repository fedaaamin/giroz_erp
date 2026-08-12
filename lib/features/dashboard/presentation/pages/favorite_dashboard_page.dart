import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/presentation/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/crm/domain/usecases/crm_usecases.dart';
import 'package:giroz_erp/features/dashboard/domain/entities/dashboard_metrics.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/detailed_favorite_widgets.dart';
import 'package:giroz_erp/features/dashboard/presentation/widgets/widget_menu_bottom_sheet.dart';
import 'package:giroz_erp/features/settings/presentation/cubit/preferences_cubit.dart';
import 'package:giroz_erp/features/settings/presentation/cubit/preferences_state.dart';
import 'package:giroz_erp/injection_container.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class FavoriteDashboardPage extends StatefulWidget {
  const FavoriteDashboardPage({super.key, required this.metrics});

  final DashboardMetrics metrics;

  @override
  State<FavoriteDashboardPage> createState() => _FavoriteDashboardPageState();
}

class _FavoriteDashboardPageState extends State<FavoriteDashboardPage> {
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
            TextButton(
              onPressed: _openMenu,
              child: Text(l10n.customize),
            ),
          ],
        ),
        body: BlocListener<PreferencesCubit, PreferencesState>(
          listenWhen: (prev, next) =>
              prev.favoriteWidgets != next.favoriteWidgets,
          listener: (context, state) => _syncCrm(),
          child: BlocBuilder<PreferencesCubit, PreferencesState>(
            buildWhen: (prev, next) =>
                prev.favoriteWidgets != next.favoriteWidgets,
            builder: (context, prefs) {
              final selected = prefs.favoriteWidgets;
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
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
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

              if (_loadingCrm &&
                  selected.any((e) => e.needsCrmAnalytics) &&
                  _crmAnalytics == null) {
                return const Center(child: CircularProgressIndicator());
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: selected.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  return DetailedFavoriteWidget(
                    type: selected[index],
                    metrics: widget.metrics,
                    crmAnalytics: _crmAnalytics,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
