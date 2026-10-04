import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/kpi/data/models/manager_kpi.dart';
import 'package:giroz_erp/features/kpi/data/repos/manager_kpi_repository.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_employee_kpi_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class ManagerEmployeeKpisPage extends StatefulWidget {
  const ManagerEmployeeKpisPage({
    super.key,
    required this.employeeId,
    required this.employeeName,
  });

  final String employeeId;
  final String employeeName;

  @override
  State<ManagerEmployeeKpisPage> createState() =>
      _ManagerEmployeeKpisPageState();
}

class _ManagerEmployeeKpisPageState extends State<ManagerEmployeeKpisPage> {
  static final _dateFmt = DateFormat('yyyy-MM-dd');

  ManagerKpiEmployee? _employee;
  bool _loading = true;
  String? _error;
  final Set<String> _openScoreIds = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final emp =
          await sl<ManagerKpiRepository>().getEmployeeById(widget.employeeId);
      if (!mounted) return;
      setState(() {
        _employee = emp;
        _loading = false;
        if (emp == null) _error = 'Employee not found';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  void _toggleScore(String id) {
    setState(() {
      if (_openScoreIds.contains(id)) {
        _openScoreIds.remove(id);
      } else {
        _openScoreIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scores = _employee?.scoresNewestFirst ?? const <ManagerKpiScore>[];

    return Scaffold(
      backgroundColor: isDark ? scheme.surface : AppColors.background,
      appBar: AppBar(
        backgroundColor: isDark ? scheme.surface : AppColors.backgroundDeep,
        elevation: 0,
        title: Text(
          widget.employeeName,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: isDark ? scheme.onSurface : AppColors.secondary,
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!),
                      const SizedBox(height: 12),
                      FilledButton(onPressed: _load, child: Text(l10n.retry)),
                    ],
                  ),
                )
              : scores.isEmpty
                  ? Center(child: Text(l10n.noKpisFound))
                  : AppPullRefresh(
                      onRefresh: _load,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                        itemCount: scores.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final s = scores[i];
                          return ManagerEmployeeKpiCard(
                            employeeId: widget.employeeId,
                            score: s,
                            expanded: _openScoreIds.contains(s.id),
                            dateFmt: _dateFmt,
                            isDark: isDark,
                            scheme: scheme,
                            l10n: l10n,
                            onToggle: () => _toggleScore(s.id),
                            onChanged: _load,
                          );
                        },
                      ),
                    ),
    );
  }
}
