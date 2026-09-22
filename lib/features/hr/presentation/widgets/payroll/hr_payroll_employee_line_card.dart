import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/domain/entities/payroll.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/payroll/hr_payroll_line_mini_row.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPayrollEmployeeLineCard extends StatelessWidget {
  const HrPayrollEmployeeLineCard({
    super.key,
    required this.line,
    required this.money,
    required this.canEdit,
    required this.selected,
    required this.onToggle,
    required this.onEdit,
    required this.l10n,
    required this.isDark,
    required this.scheme,
  });

  final PayrollEmployeeLine line;
  final NumberFormat money;
  final bool canEdit;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback? onEdit;
  final AppLocalizations l10n;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 12, 12),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected
              ? AppColors.secondary.withValues(alpha: 0.5)
              : scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (canEdit)
                Checkbox(value: selected, onChanged: (_) => onToggle())
              else
                const SizedBox(width: 8),
              Expanded(
                child: Text(
                  line.employeeName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (line.confirmed)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    l10n.confirmed,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ),
              if (onEdit != null)
                IconButton(
                  tooltip: l10n.edit,
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_document, color: AppColors.secondary),
                ),
            ],
          ),
          HrPayrollLineMiniRow(
            label: l10n.grossSalary,
            value: money.format(line.grossSalary),
            scheme: scheme,
          ),
          HrPayrollLineMiniRow(
            label: l10n.taxes,
            value: money.format(line.taxes),
            scheme: scheme,
          ),
          HrPayrollLineMiniRow(
            label: l10n.bonus,
            value: money.format(line.bonus),
            scheme: scheme,
          ),
          HrPayrollLineMiniRow(
            label: l10n.deductions,
            value: money.format(line.deduction),
            scheme: scheme,
          ),
          HrPayrollLineMiniRow(
            label: l10n.insurance,
            value: money.format(line.insurance),
            scheme: scheme,
          ),
          HrPayrollLineMiniRow(
            label: l10n.benefit,
            value: money.format(line.benefit),
            scheme: scheme,
          ),
          HrPayrollLineMiniRow(
            label: l10n.netSalary,
            value: money.format(line.netSalary),
            scheme: scheme,
            bold: true,
          ),
          HrPayrollLineMiniRow(
            label: l10n.totalLoans,
            value: money.format(line.totalLoans),
            scheme: scheme,
          ),
          HrPayrollLineMiniRow(
            label: l10n.paymentStatus,
            value: line.paymentStatus,
            scheme: scheme,
          ),
        ],
      ),
    );
  }
}
