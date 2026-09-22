import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_dashboard_sheet_shell.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_payslip_filter_fields.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/dashboard/hr_payslip_filter_result.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrSearchFilterSheet extends StatefulWidget {
  const HrSearchFilterSheet({super.key});

  @override
  State<HrSearchFilterSheet> createState() => _HrSearchFilterSheetState();
}

class _HrSearchFilterSheetState extends State<HrSearchFilterSheet> {
  String? _payroll = '08-July_14-July_2026';
  String? _department = 'finance department';
  String? _employee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return HrDashboardSheetShell(
      title: l10n.advancedSearch,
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
            leftLabel: l10n.cancel,
            rightLabel: l10n.search,
            onLeft: () => Navigator.pop(context),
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
