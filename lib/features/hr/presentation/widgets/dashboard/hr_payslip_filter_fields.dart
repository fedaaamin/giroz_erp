import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_sheet_shell.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_text.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrPayslipFilterFields extends StatelessWidget {
  const HrPayslipFilterFields({
    super.key,
    required this.payroll,
    required this.department,
    required this.employee,
    required this.onPayroll,
    required this.onDepartment,
    required this.onEmployee,
  });

  final String? payroll;
  final String? department;
  final String? employee;
  final ValueChanged<String?> onPayroll;
  final ValueChanged<String?> onDepartment;
  final ValueChanged<String?> onEmployee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HrDashboardFieldLabel(hrDashboardText(context, 'Select PayRoll')),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: payroll,
          decoration: hrDashboardFieldDeco(scheme, isDark),
          items: const [
            DropdownMenuItem(
              value: '08-July_14-July_2026',
              child: Text('08-July_14-July_2026', overflow: TextOverflow.ellipsis),
            ),
            DropdownMenuItem(
              value: '01-July_07-July_2026',
              child: Text('01-July_07-July_2026', overflow: TextOverflow.ellipsis),
            ),
          ],
          onChanged: onPayroll,
        ),
        const SizedBox(height: 12),
        HrDashboardFieldLabel(hrDashboardText(context, 'Select Department')),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: department,
          decoration: hrDashboardFieldDeco(scheme, isDark),
          items: [
            DropdownMenuItem(
              value: 'finance department',
              child: Text(hrDashboardText(context, 'finance department')),
            ),
            DropdownMenuItem(
              value: 'engineering',
              child: Text(hrDashboardText(context, 'engineering')),
            ),
            DropdownMenuItem(
              value: 'human resources',
              child: Text(hrDashboardText(context, 'human resources')),
            ),
          ],
          onChanged: onDepartment,
        ),
        const SizedBox(height: 12),
        HrDashboardFieldLabel(hrDashboardText(context, 'Select Employees')),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: employee,
          decoration: hrDashboardFieldDeco(scheme, isDark),
          hint: Text(l10n.pleaseSelect),
          items: const [
            DropdownMenuItem(value: 'Elena Rodriguez', child: Text('Elena Rodriguez')),
            DropdownMenuItem(value: 'John Doe', child: Text('John Doe')),
            DropdownMenuItem(value: 'Jane Smith', child: Text('Jane Smith')),
          ],
          onChanged: onEmployee,
        ),
      ],
    );
  }
}
