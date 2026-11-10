import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_sheet_shell.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_dashboard_text.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrSearchFilterFields extends StatelessWidget {
  const HrSearchFilterFields({
    super.key,
    required this.lookups,
    required this.payrollId,
    required this.departmentId,
    required this.employeeId,
    required this.onPayroll,
    required this.onDepartment,
    required this.onEmployee,
  });

  final HrDashboardFilterLookups lookups;
  final int? payrollId;
  final int? departmentId;
  final String? employeeId;
  final ValueChanged<int?> onPayroll;
  final ValueChanged<int?> onDepartment;
  final ValueChanged<String?> onEmployee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final selectedDepartmentName = _departmentName(lookups, departmentId);
    final employees = selectedDepartmentName == null
        ? lookups.employees
        : [
            for (final employee in lookups.employees)
              if (employee.departmentName == selectedDepartmentName) employee,
          ];

    final safeEmployeeId =
        employees.any((e) => e.id == employeeId) ? employeeId : null;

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
        const SizedBox(height: 12),
        HrDashboardFieldLabel(hrDashboardText(context, 'Select Employees')),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: safeEmployeeId,
          decoration: hrDashboardFieldDeco(scheme, isDark),
          hint: Text(l10n.pleaseSelect),
          items: [
            for (final employee in employees)
              DropdownMenuItem(
                value: employee.id,
                child: Text(employee.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onEmployee,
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

String? _departmentName(HrDashboardFilterLookups lookups, int? departmentId) {
  if (departmentId == null) return null;
  for (final department in lookups.departments) {
    if (department.id == departmentId) return department.name;
  }
  return null;
}
