import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/domain/entities/payroll.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';


class HrPayrollPeriodCard extends StatelessWidget {
  const HrPayrollPeriodCard({super.key, 
    required this.period,
    required this.isLatest,
    required this.money,
    required this.dateFmt,
    required this.isDark,
    required this.scheme,
    required this.onTap,
  });

  final PayrollPeriod period;
  final bool isLatest;
  final NumberFormat money;
  final DateFormat dateFmt;
  final bool isDark;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerHigh : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isLatest
                  ? AppColors.secondary.withValues(alpha: 0.45)
                  : scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      period.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                  if (isLatest)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        l10n.latest,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              HrPayrollKV(
                label: l10n.startDate,
                value: dateFmt.format(period.startDate),
              ),
              HrPayrollKV(
                label: l10n.endDate,
                value: dateFmt.format(period.endDate),
              ),
              const Divider(height: 18),
              HrPayrollKV(
                label: l10n.totalGrossSalary,
                value: money.format(period.totalGrossSalary),
              ),
              HrPayrollKV(
                label: l10n.totalTaxes,
                value: money.format(period.totalTaxes),
              ),
              HrPayrollKV(
                label: l10n.totalBonuses,
                value: money.format(period.totalBonuses),
                valueColor: const Color(0xFF2E7D32),
              ),
              HrPayrollKV(
                label: l10n.totalDeduction,
                value: money.format(period.totalDeduction),
                valueColor: const Color(0xFFC62828),
              ),
              HrPayrollKV(
                label: l10n.totalNetSalary,
                value: money.format(period.totalNetSalary),
                bold: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class HrPayrollKV extends StatelessWidget {
  const HrPayrollKV({super.key, 
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 14 : 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: valueColor ?? (bold ? AppColors.secondary : null),
            ),
          ),
        ],
      ),
    );
  }
}
