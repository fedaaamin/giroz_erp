import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_sheet_shell.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_text.dart';

class HrAttendanceFilterFields extends StatelessWidget {
  const HrAttendanceFilterFields({
    super.key,
    required this.lookups,
    required this.payrollId,
    required this.departmentId,
    required this.onPayroll,
    required this.onDepartment,
  });

  final HrDashboardFilterLookups lookups;
  final int? payrollId;
  final int? departmentId;
  final ValueChanged<int?> onPayroll;
  final ValueChanged<int?> onDepartment;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HrDashboardFieldLabel(hrDashboardText(context, 'Select PayRoll')),
        DropdownButtonFormField<int>(
          isExpanded: true,
          initialValue: _safePayrollId(lookups, payrollId),
          decoration: hrDashboardFieldDeco(scheme, isDark),
          items: [
            for (final payroll in lookups.payrolls)
              DropdownMenuItem(
                value: payroll.id,
                child: Text(payroll.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onPayroll,
        ),
        const SizedBox(height: 12),
        HrDashboardFieldLabel(hrDashboardText(context, 'Select Department')),
        DropdownButtonFormField<int>(
          isExpanded: true,
          initialValue: _safeDepartmentId(lookups, departmentId),
          decoration: hrDashboardFieldDeco(scheme, isDark),
          items: [
            for (final department in lookups.departments)
              DropdownMenuItem(
                value: department.id,
                child: Text(department.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onDepartment,
        ),
      ],
    );
  }
}

int? _safePayrollId(HrDashboardFilterLookups lookups, int? payrollId) {
  if (payrollId == null) return null;
  for (final payroll in lookups.payrolls) {
    if (payroll.id == payrollId) return payrollId;
  }
  return null;
}

int? _safeDepartmentId(HrDashboardFilterLookups lookups, int? departmentId) {
  if (departmentId == null) return null;
  for (final department in lookups.departments) {
    if (department.id == departmentId) return departmentId;
  }
  return null;
}
