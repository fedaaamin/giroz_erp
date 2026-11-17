import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/payroll/payroll.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/payroll/hr_payroll_chip_metric.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/payroll/hr_payroll_soft_tones.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPayrollPeriodCard extends StatelessWidget {
  const HrPayrollPeriodCard({
    super.key,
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


    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [scheme.surfaceContainerHigh, scheme.surface]
                : [Colors.white, const Color(0xFFF7FAFF)],
          ),
          color: isDark
              ? scheme.surfaceContainerHigh.withValues(alpha: 0.75)
              : Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isLatest
                ? (isDark
                    ? HrPayrollSoftTones.latestFg.withValues(alpha: 0.45)
                    : HrPayrollSoftTones.latestBorder)
                : (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : HrPayrollSoftTones.border),
            width: isLatest ? 1.4 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF004AC6).withValues(alpha: 0.07),
              blurRadius: 25,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    period.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? scheme.onSurface
                          : HrPayrollSoftTones.ink,
                    ),
                  ),
                ),
                if (isLatest)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? HrPayrollSoftTones.latestFg.withValues(
                              alpha: 0.22,
                            )
                          : HrPayrollSoftTones.mistLatest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      l10n.latest,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFFC9B6EA)
                            : HrPayrollSoftTones.latestFg,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              '${dateFmt.format(period.startDate)}  ·  ${dateFmt.format(period.endDate)}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    l10n.totalNetSalary,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
                    ),
                  ),
                ),
                Text(
                  money.format(period.totalNetSalary),
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: isDark
                        ? Colors.white
                        : HrPayrollSoftTones.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                HrPayrollChipMetric(
                  label: l10n.totalGrossSalary,
                  value: money.format(period.totalGrossSalary),
                  background: isDark
                      ? HrPayrollSoftTones.blueFg.withValues(alpha: 0.16)
                      : HrPayrollSoftTones.mistBlue,
                  foreground: isDark
                      ? Colors.white70
                      : HrPayrollSoftTones.blueFg,
                ),
                HrPayrollChipMetric(
                  label: l10n.totalTaxes,
                  value: money.format(period.totalTaxes),
                  background: isDark
                      ? HrPayrollSoftTones.amberFg.withValues(alpha: 0.16)
                      : HrPayrollSoftTones.mistAmber,
                  foreground: isDark
                      ? const Color(0xFFE8C98A)
                      : HrPayrollSoftTones.amberFg,
                ),
                HrPayrollChipMetric(
                  label: l10n.totalBonuses,
                  value: money.format(period.totalBonuses),
                  background: isDark
                      ? HrPayrollSoftTones.greenFg.withValues(alpha: 0.16)
                      : HrPayrollSoftTones.mistGreen,
                  foreground: isDark
                      ? const Color(0xFF9CCBB3)
                      : HrPayrollSoftTones.greenFg,
                ),
                HrPayrollChipMetric(
                  label: l10n.totalDeduction,
                  value: money.format(period.totalDeduction),
                  background: isDark
                      ? HrPayrollSoftTones.roseFg.withValues(alpha: 0.16)
                      : HrPayrollSoftTones.mistRose,
                  foreground: isDark
                      ? const Color(0xFFE0A8A8)
                      : HrPayrollSoftTones.roseFg,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
