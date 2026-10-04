import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_score_detail_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/employee_kpi_category_card.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/employee/employee_kpi_summary_header.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class EmployeeKpiDetailsPage extends StatelessWidget {
  const EmployeeKpiDetailsPage({super.key, required this.scoreId});

  final String scoreId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<KpiScoreDetailCubit>()..load(scoreId),
      child: const _KpiDetailsView(),
    );
  }
}

class _KpiDetailsView extends StatelessWidget {
  const _KpiDetailsView();

  static final _dateFmt = DateFormat('d MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: isDark ? scheme.surface : AppColors.background,
      appBar: AppBar(
        backgroundColor: isDark ? scheme.surface : AppColors.backgroundDeep,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          l10n.kpi,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: isDark ? scheme.onSurface : AppColors.secondary,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<KpiScoreDetailCubit, KpiScoreDetailState>(
        builder: (context, state) {
          if (state.isLoading && state.detail == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.hasError && state.detail == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.errorMessage ?? l10n.errorGeneric),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () =>
                          context.read<KpiScoreDetailCubit>().reload(),
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            );
          }

          final d = state.detail;
          if (d == null) {
            return Center(child: Text(l10n.noKpisFound));
          }

          final range = _range(d.cycleStartDate, d.cycleEndDate);

          return AppPullRefresh(
            onRefresh: () => context.read<KpiScoreDetailCubit>().load(d.id),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                EmployeeKpiSummaryHeader(
                  dateRange: range,
                  statusName: d.statusName ?? '—',
                  managerName: d.managerName ?? '—',
                  total: d.totalScore,
                  employee: d.totalEmployeeScore,
                  manager: d.totalManagerScore,
                  l10n: l10n,
                ),
                const SizedBox(height: 14),
                for (final cat in d.categories) ...[
                  EmployeeKpiCategoryCard(
                    category: cat,
                    expanded: state.expandedCategoryIds.contains(cat.id),
                    isAr: isAr,
                    isDark: isDark,
                    scheme: scheme,
                    l10n: l10n,
                    onToggle: () => context
                        .read<KpiScoreDetailCubit>()
                        .toggleCategory(cat.id),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  static String _range(DateTime? start, DateTime? end) {
    if (start == null && end == null) return '—';
    if (start == null) return _dateFmt.format(end!);
    if (end == null) return _dateFmt.format(start);
    return '${_dateFmt.format(start)} - ${_dateFmt.format(end)}';
  }
}
