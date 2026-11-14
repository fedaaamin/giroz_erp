import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_module_app_bar.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_scores_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/screens/employee_kpi_details_page.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/employee_kpi_list_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Employee HR KPI tab — cycles from `GET /api/kpi-scores` listed directly.
class EmployeeKpiPage extends StatelessWidget {
  const EmployeeKpiPage({
    super.key,
    this.onHome,
    this.onAvatar,
  });

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<KpiScoresCubit>()..load(),
      child: _EmployeeKpiView(onHome: onHome, onAvatar: onAvatar),
    );
  }
}

class _EmployeeKpiView extends StatelessWidget {
  const _EmployeeKpiView({this.onHome, this.onAvatar});

  final VoidCallback? onHome;
  final VoidCallback? onAvatar;

  static final _dateFmt = DateFormat('d/M/yyyy');

  Future<void> _openCycle(BuildContext context, String scoreId) async {
    await Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => EmployeeKpiDetailsPage(scoreId: scoreId),
      ),
    );
    if (!context.mounted) return;
    await context.read<KpiScoresCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        HrModuleAppBar(
          onHome: onHome,
          title: l10n.kpi,
          onAvatar: onAvatar,
        ),
        Expanded(
          child: BlocBuilder<KpiScoresCubit, KpiScoresState>(
            builder: (context, state) {
              if (state.isLoading && state.items.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.hasError && state.items.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.errorMessage ?? l10n.errorGeneric),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => context.read<KpiScoresCubit>().load(),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                );
              }
              if (state.items.isEmpty) {
                return Center(child: Text(l10n.noKpisFound));
              }

              final cycles = List<KpiScoreListItemModel>.from(state.items)
                ..sort((a, b) {
                  final aEnd = a.cycleEndDate ??
                      a.cycleStartDate ??
                      DateTime.fromMillisecondsSinceEpoch(0);
                  final bEnd = b.cycleEndDate ??
                      b.cycleStartDate ??
                      DateTime.fromMillisecondsSinceEpoch(0);
                  return bEnd.compareTo(aEnd);
                });

              return AppPullRefresh(
                onRefresh: () => context.read<KpiScoresCubit>().load(),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  itemCount: cycles.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = cycles[index];
                    return EmployeeKpiListCard(
                      item: item,
                      dateFmt: _dateFmt,
                      scheme: scheme,
                      isDark: isDark,
                      l10n: l10n,
                      onTap: () => _openCycle(context, item.id),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
