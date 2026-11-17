import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/kpi_employee_cycles_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/screens/manager_kpi_details_page.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/shared/kpi_cycles_list.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Team-employee cycles: opens manager review detail.
class ManagerEmployeeKpisBody extends StatelessWidget {
  const ManagerEmployeeKpisBody({
    super.key,
    required this.employeeId,
    required this.employeeName,
  });

  final String employeeId;
  final String employeeName;

  Future<void> _reload(BuildContext context) {
    return context
        .read<KpiEmployeeCyclesCubit>()
        .reloadEmployeeScores(employeeId);
  }

  Future<void> _openCycle(BuildContext context, String scoreId) async {
    await Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => ManagerKpiDetailsPage(scoreId: scoreId),
      ),
    );
    if (!context.mounted) return;
    await _reload(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          title: Text(
            l10n.hrKpi,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: isDark ? scheme.onSurface : AppColors.secondary,
            ),
          ),
        ),
        body: KpiCyclesList(
          employeeName: employeeName,
          onOpenCycle: _openCycle,
        ),
      ),
    );
  }
}
