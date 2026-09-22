import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_sheet_shell.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_payslip_filter_fields.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_payslip_filter_result.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrPayslipFilterSheet extends StatefulWidget {
  const HrPayslipFilterSheet({super.key});

  @override
  State<HrPayslipFilterSheet> createState() => _HrPayslipFilterSheetState();
}

class _HrPayslipFilterSheetState extends State<HrPayslipFilterSheet> {
  String? _payroll = '08-July_14-July_2026';
  String? _department = 'finance department';
  String? _employee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return HrDashboardSheetShell(
      title: l10n.filterOptions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HrPayslipFilterFields(
            payroll: _payroll,
            department: _department,
            employee: _employee,
            onPayroll: (v) => setState(() => _payroll = v),
            onDepartment: (v) => setState(() => _department = v),
            onEmployee: (v) => setState(() => _employee = v),
          ),
          const SizedBox(height: 20),
          HrDashboardSheetActions(
            leftLabel: l10n.reset,
            rightLabel: l10n.apply,
            onLeft: () {
              setState(() {
                _payroll = '08-July_14-July_2026';
                _department = 'finance department';
                _employee = null;
              });
            },
            onRight: () => Navigator.pop(
              context,
              HrPayslipFilterResult(
                payroll: _payroll,
                department: _department,
                employee: _employee,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
