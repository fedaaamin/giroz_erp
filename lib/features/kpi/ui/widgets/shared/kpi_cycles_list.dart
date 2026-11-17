import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_employee_cycles_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_employee_kpi_header.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_cycle_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Shared cycles list chrome (header + cycle cards).
class KpiCyclesList extends StatelessWidget {
  const KpiCyclesList({
    super.key,
    required this.employeeName,
    required this.onOpenCycle,
  });

  final String employeeName;
  final void Function(BuildContext context, String scoreId) onOpenCycle;

  static final _dateFmt = DateFormat('d/M/yyyy');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<KpiEmployeeCyclesCubit, KpiEmployeeCyclesState>(
      builder: (context, state) {
        final sorted = [...state.scores]
          ..sort((a, b) => b.endDate.compareTo(a.endDate));

        if (state.isLoading && sorted.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (sorted.isEmpty) {
          return Center(child: Text(l10n.noKpisFound));
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 28),
          itemCount: sorted.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == 0) {
              return ManagerEmployeeKpiHeader(
                employeeName: employeeName,
                cycleCount: sorted.length,
                isDark: isDark,
                scheme: scheme,
              );
            }
            final score = sorted[index - 1];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ManagerKpiCycleCard(
                score: score,
                dateFmt: _dateFmt,
                isDark: isDark,
                scheme: scheme,
                l10n: l10n,
                onTap: () => onOpenCycle(context, score.id),
              ),
            );
          },
        );
      },
    );
  }
}
