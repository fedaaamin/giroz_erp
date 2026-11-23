import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_attendance_filter_fields.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_attendance_filter_result.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_dashboard_filters_gate.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_filter_sheet_shell.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrDashboardAttendanceFilterSheet extends StatefulWidget {
  const HrDashboardAttendanceFilterSheet({
    super.key,
    this.initialPayrollId,
    this.initialDepartmentId,
  });

  final int? initialPayrollId;
  final int? initialDepartmentId;

  @override
  State<HrDashboardAttendanceFilterSheet> createState() =>
      _HrDashboardAttendanceFilterSheetState();
}

class _HrDashboardAttendanceFilterSheetState
    extends State<HrDashboardAttendanceFilterSheet> {
  int? _payrollId;
  int? _departmentId;
  bool _seeded = false;

  @override
  void initState() {
    super.initState();
    _payrollId = widget.initialPayrollId;
    _departmentId = widget.initialDepartmentId;
  }

  void _seedFromLookups(HrDashboardFilterLookups lookups) {
    if (_seeded) return;
    _seeded = true;
    setState(() {
      _payrollId ??= lookups.payrolls.isEmpty
          ? null
          : lookups.payrolls.first.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return HrFilterSheetShell(
      title: l10n.filterOptions,
      child: HrDashboardFiltersGate(
        onReady: _seedFromLookups,
        builder: (context, lookups) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HrDashboardAttendanceFilterFields(
                key: ValueKey('${_payrollId}_$_departmentId'),
                lookups: lookups,
                payrollId: _payrollId,
                departmentId: _departmentId,
                onPayroll: (value) => setState(() => _payrollId = value),
                onDepartment: (value) => setState(() => _departmentId = value),
              ),
              const SizedBox(height: 20),
              HrFilterSheetActions(
                leftLabel: l10n.reset,
                rightLabel: l10n.apply,
                onLeft: () {
                  setState(() {
                    _payrollId = lookups.payrolls.isEmpty
                        ? null
                        : lookups.payrolls.first.id;
                    _departmentId = null;
                  });
                },
                onRight: () => Navigator.pop(
                  context,
                  HrDashboardAttendanceFilterResult(
                    payrollId: _payrollId,
                    departmentId: _departmentId,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
