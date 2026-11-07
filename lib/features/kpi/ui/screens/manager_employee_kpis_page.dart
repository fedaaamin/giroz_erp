import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/routing/app_page_route.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/core/widgets/app_scaffold_background.dart';
import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/data/repos/manager_kpi_repository.dart';
import 'package:giroz_erp/features/kpi/ui/screens/manager_kpi_details_page.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_employee_kpi_header.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_cycle_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class ManagerEmployeeKpisPage extends StatefulWidget {
  const ManagerEmployeeKpisPage({
    super.key,
    required this.employeeId,
    required this.employeeName,
    required this.scores,
  });

  final String employeeId;
  final String employeeName;
  final List<ManagerKpiScore> scores;

  @override
  State<ManagerEmployeeKpisPage> createState() =>
      _ManagerEmployeeKpisPageState();
}

class _ManagerEmployeeKpisPageState extends State<ManagerEmployeeKpisPage> {
  static final _dateFmt = DateFormat('d/M/yyyy');

  late List<ManagerKpiScore> _scores;

  @override
  void initState() {
    super.initState();
    _scores = List<ManagerKpiScore>.from(widget.scores);
  }

  Future<void> _reloadScores() async {
    final employees = await sl<ManagerKpiRepository>().getEmployees();
    if (!mounted) return;
    for (final employee in employees) {
      if (employee.id != widget.employeeId) continue;
      setState(() => _scores = List<ManagerKpiScore>.from(employee.scores));
      return;
    }
  }

  Future<void> _openCycle(String scoreId) async {
    await Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => ManagerKpiDetailsPage(scoreId: scoreId),
      ),
    );
    await _reloadScores();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sorted = [..._scores]..sort((a, b) => b.endDate.compareTo(a.endDate));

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
        body: sorted.isEmpty
            ? Center(child: Text(l10n.noKpisFound))
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(0, 4, 0, 28),
                itemCount: sorted.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return ManagerEmployeeKpiHeader(
                      employeeName: widget.employeeName,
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
                      onTap: () => _openCycle(score.id),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
