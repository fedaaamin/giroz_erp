import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_filter_lookups.dart';
import 'package:giroz_erp/features/kpi/logic/cubit/manager_kpi_cubit.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_filter_form.dart';
import 'package:giroz_erp/features/kpi/ui/widgets/manager/manager_kpi_filter_result.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

export 'manager_kpi_filter_result.dart';

class ManagerKpiFilterSheet extends StatefulWidget {
  const ManagerKpiFilterSheet({
    super.key,
    required this.initialQuery,
    this.employeeId,
    this.statusId,
    this.cycleId,
  });

  final String initialQuery;
  final String? employeeId;
  final int? statusId;
  final String? cycleId;

  @override
  State<ManagerKpiFilterSheet> createState() => _ManagerKpiFilterSheetState();
}

class _ManagerKpiFilterSheetState extends State<ManagerKpiFilterSheet> {
  late final TextEditingController _query;
  String? _employeeId;
  int? _statusId;
  String? _cycleId;

  @override
  void initState() {
    super.initState();
    _query = TextEditingController(text: widget.initialQuery);
    _employeeId = widget.employeeId;
    _statusId = widget.statusId;
    _cycleId = widget.cycleId;
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: isDark ? scheme.surface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: BlocBuilder<ManagerKpiListCubit, ManagerKpiListState>(
            builder: (context, state) {
              final employeeId = _safeEmployeeId(
                state.lookups.employees,
                _employeeId,
              );
              final statusId = _safeStatusId(
                state.lookups.statuses,
                _statusId,
              );
              final cycleId = _safeCycleId(state.lookups.cycles, _cycleId);

              return ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.85,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: scheme.outlineVariant.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.filters,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(
                              context,
                              const ManagerKpiFilterResult(
                                query: '',
                                reset: true,
                              ),
                            ),
                            child: Text(l10n.reset),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (state.lookupsLoading)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: LinearProgressIndicator(minHeight: 2),
                        ),
                      ManagerKpiFilterForm(
                        lookups: state.lookups,
                        queryController: _query,
                        employeeId: employeeId,
                        statusId: statusId,
                        cycleId: cycleId,
                        onEmployeeChanged: (v) =>
                            setState(() => _employeeId = v),
                        onStatusChanged: (v) =>
                            setState(() => _statusId = v),
                        onCycleChanged: (v) => setState(() => _cycleId = v),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

String? _safeEmployeeId(
  List<HrDashboardEmployeeLookup> items,
  String? id,
) {
  if (id == null || id.trim().isEmpty) return null;
  for (final item in items) {
    if (item.id == id) return id;
  }
  return null;
}

int? _safeStatusId(List<HrDashboardIdName> items, int? id) {
  if (id == null) return null;
  for (final item in items) {
    if (item.id == id) return id;
  }
  return null;
}

String? _safeCycleId(List<KpiFilterCycleLookup> items, String? id) {
  if (id == null || id.trim().isEmpty) return null;
  for (final item in items) {
    if (item.id == id) return id;
  }
  return null;
}
