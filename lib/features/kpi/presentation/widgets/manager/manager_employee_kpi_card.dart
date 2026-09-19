import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/kpi/domain/entities/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/presentation/cubits/manager_kpi_cubit.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_category_list.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_date_chip.dart';
import 'package:giroz_erp/features/kpi/presentation/widgets/manager/manager_kpi_info_row.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class ManagerEmployeeKpiCard extends StatelessWidget {
  const ManagerEmployeeKpiCard({
    super.key,
    required this.employeeId,
    required this.score,
    required this.expanded,
    required this.dateFmt,
    required this.isDark,
    required this.scheme,
    required this.l10n,
    required this.onToggle,
    required this.onChanged,
  });

  final String employeeId;
  final ManagerKpiScore score;
  final bool expanded;
  final DateFormat dateFmt;
  final bool isDark;
  final ColorScheme scheme;
  final AppLocalizations l10n;
  final VoidCallback onToggle;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.secondaryBright,
      elevation: isDark ? 0 : 2,
      shadowColor: AppColors.secondary.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: expanded
                ? AppColors.secondary.withValues(alpha: 0.45)
                : scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Icon(
                        expanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: Colors.white,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: ManagerKpiDateChip(
                            label: l10n.startDate,
                            value: dateFmt.format(score.startDate),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ManagerKpiDateChip(
                            label: l10n.endDate,
                            value: dateFmt.format(score.endDate),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ManagerKpiInfoRow(
                      label: l10n.status,
                      value: score.statusName,
                    ),
                    ManagerKpiInfoRow(
                      label: l10n.employeeScore,
                      value: '${score.totalEmployeeScore ?? '—'}',
                    ),
                    ManagerKpiInfoRow(
                      label: l10n.managerScore,
                      value: '${score.totalManagerScore ?? '—'}',
                    ),
                    ManagerKpiInfoRow(
                      label: l10n.total,
                      value: '${score.totalScore ?? 0}',
                      last: true,
                    ),
                  ],
                ),
              ),
            ),
            if (expanded)
              ColoredBox(
                color: isDark ? scheme.surfaceContainerHigh : Colors.white,
                child: BlocProvider(
                  key: ValueKey('kpi-row-${score.id}'),
                  create: (_) => sl<ManagerKpiDetailCubit>()
                    ..load(employeeId: employeeId, scoreId: score.id),
                  child: BlocConsumer<ManagerKpiDetailCubit,
                      ManagerKpiDetailState>(
                    listenWhen: (p, n) =>
                        p.actionMessage != n.actionMessage ||
                        p.errorMessage != n.errorMessage,
                    listener: (context, state) {
                      final msg = state.actionMessage ?? state.errorMessage;
                      if (msg == null || msg.isEmpty) return;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(content: Text(msg)));
                      if (state.actionMessage != null) onChanged();
                    },
                    builder: (context, state) {
                      if (state.isLoading) {
                        return const Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final detail = state.score;
                      if (detail == null) {
                        return Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(state.errorMessage ?? '—'),
                        );
                      }
                      return ManagerKpiCategoryList(
                        score: detail,
                        canEdit: state.canEdit,
                        isDark: isDark,
                        scheme: scheme,
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
