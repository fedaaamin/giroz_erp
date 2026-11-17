import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/payroll/payslip_models.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_amt.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_chip.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPayslipCard extends StatelessWidget {
  const HrPayslipCard({
    super.key,
    required this.item,
    required this.money,
    required this.dateFmt,
    required this.scheme,
    required this.isDark,
    required this.l10n,
    required this.onTap,
  });

  final PayslipListItemModel item;
  final NumberFormat money;
  final DateFormat dateFmt;
  final ColorScheme scheme;
  final bool isDark;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerHigh : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.periodName ?? '—',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: isDark ? scheme.onSurface : AppColors.secondary,
                      ),
                    ),
                  ),
                  if (item.isCurrent)
                    HrPayslipChip(
                      text: l10n.current,
                      bg: const Color(0xFFE8F5E9),
                      fg: const Color(0xFF2E7D32),
                    ),
                  if ((item.status ?? '').isNotEmpty) ...[
                    const SizedBox(width: 6),
                    HrPayslipChip(
                      text: item.status!,
                      bg: const Color(0xFFFFF3CD),
                      fg: const Color(0xFFB45309),
                    ),
                  ],
                ],
              ),
              if (item.payrollDate != null) ...[
                const SizedBox(height: 4),
                Text(
                  dateFmt.format(item.payrollDate!),
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: HrPayslipAmt(
                      label: l10n.grossSalary,
                      value: money.format(item.grossSalary ?? 0),
                      scheme: scheme,
                    ),
                  ),
                  Expanded(
                    child: HrPayslipAmt(
                      label: l10n.netSalary,
                      value: money.format(item.netSalary ?? 0),
                      scheme: scheme,
                      emphasize: true,
                    ),
                  ),
                ],
              ),
              if (item.totalBonus != null || item.totalDeductions != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (item.totalBonus != null)
                      Expanded(
                        child: HrPayslipAmt(
                          label: l10n.bonus,
                          value: money.format(item.totalBonus),
                          scheme: scheme,
                          tint: const Color(0xFF2E7D32),
                        ),
                      ),
                    if (item.totalDeductions != null)
                      Expanded(
                        child: HrPayslipAmt(
                          label: l10n.deductions,
                          value: money.format(item.totalDeductions),
                          scheme: scheme,
                          tint: const Color(0xFFC62828),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
