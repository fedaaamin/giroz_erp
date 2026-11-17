import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/payroll/payslip_models.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_y_metric.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPayslipYearlyCard extends StatelessWidget {
  const HrPayslipYearlyCard({
    super.key,
    required this.yearly,
    required this.money,
    required this.l10n,
  });

  final YearlyPayslipSummaryModel yearly;
  final NumberFormat money;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E4B9C), Color(0xFF163A7A)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.yearlySummary,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: HrPayslipYMetric(
                  label: l10n.netSalary,
                  value: money.format(yearly.totalNetSalary ?? 0),
                ),
              ),
              Expanded(
                child: HrPayslipYMetric(
                  label: l10n.grossSalary,
                  value: money.format(yearly.totalGrossSalary ?? 0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: HrPayslipYMetric(
                  label: l10n.taxes,
                  value: money.format(yearly.totalTaxes ?? 0),
                  small: true,
                ),
              ),
              Expanded(
                child: HrPayslipYMetric(
                  label: l10n.insurance,
                  value: money.format(yearly.totalInsurance ?? 0),
                  small: true,
                ),
              ),
              Expanded(
                child: HrPayslipYMetric(
                  label: l10n.loanRepayments,
                  value: money.format(yearly.totalLoanRepayments ?? 0),
                  small: true,
                ),
              ),
            ],
          ),
          if (yearly.totalBonus != null || yearly.totalDeductions != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: HrPayslipYMetric(
                    label: l10n.totalBonus,
                    value: money.format(yearly.totalBonus ?? 0),
                    small: true,
                  ),
                ),
                Expanded(
                  child: HrPayslipYMetric(
                    label: l10n.totalDeductions,
                    value: money.format(yearly.totalDeductions ?? 0),
                    small: true,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
