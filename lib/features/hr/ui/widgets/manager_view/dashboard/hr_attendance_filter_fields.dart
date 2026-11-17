import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_filter_lookups.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_filter_sheet_shell.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_safe_selected_id.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrDashboardAttendanceFilterFields extends StatelessWidget {
  const HrDashboardAttendanceFilterFields({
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
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HrFilterFieldLabel(l10n.hrDashboardSelectPayroll),
        DropdownButtonFormField<int>(
          isExpanded: true,
          initialValue: safeSelectedId(
            existingIds: lookups.payrolls.map((payroll) => payroll.id),
            id: payrollId,
          ),
          decoration: hrFilterFieldDeco(scheme, isDark),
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
        HrFilterFieldLabel(l10n.hrDashboardSelectDepartment),
        DropdownButtonFormField<int>(
          isExpanded: true,
          initialValue: safeSelectedId(
            existingIds: lookups.departments.map((department) => department.id),
            id: departmentId,
          ),
          decoration: hrFilterFieldDeco(scheme, isDark),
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
