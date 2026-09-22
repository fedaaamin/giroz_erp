import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/domain/entities/payroll.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/payroll/hr_payroll_summary_row.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPayrollPeriodSummaryCard extends StatelessWidget {
  const HrPayrollPeriodSummaryCard({
    super.key,
    required this.period,
    required this.money,
    required this.dateFmt,
    required this.canEdit,
    required this.l10n,
    required this.isDark,
    required this.scheme,
  });

  final PayrollPeriod period;
  final NumberFormat money;
  final DateFormat dateFmt;
  final bool canEdit;
  final AppLocalizations l10n;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        children: [
          HrPayrollSummaryRow(
            label: l10n.startDate,
            value: dateFmt.format(period.startDate),
          ),
          HrPayrollSummaryRow(
            label: l10n.endDate,
            value: dateFmt.format(period.endDate),
          ),
          HrPayrollSummaryRow(label: l10n.cycleType, value: period.cycleType),
          const Divider(height: 18),
          HrPayrollSummaryRow(
            label: l10n.totalGrossSalary,
            value: money.format(period.totalGrossSalary),
          ),
          HrPayrollSummaryRow(
            label: l10n.totalNetSalary,
            value: money.format(period.totalNetSalary),
          ),
          HrPayrollSummaryRow(
            label: l10n.totalTaxes,
            value: money.format(period.totalTaxes),
          ),
          HrPayrollSummaryRow(
            label: l10n.totalBonuses,
            value: money.format(period.totalBonuses),
          ),
          HrPayrollSummaryRow(
            label: l10n.totalDeduction,
            value: money.format(period.totalDeduction),
          ),
          if (canEdit) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.latestEditableHint,
                style: TextStyle(
                  fontSize: 11,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
