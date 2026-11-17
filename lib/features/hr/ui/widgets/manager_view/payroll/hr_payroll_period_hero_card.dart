import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/payroll/payroll.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/payroll/hr_payroll_bento_tile.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/payroll/hr_payroll_soft_tones.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPayrollPeriodHeroCard extends StatelessWidget {
  const HrPayrollPeriodHeroCard({
    super.key,
    required this.period,
    required this.money,
    required this.dateFmt,
    required this.l10n,
    required this.scheme,
    required this.isDark,
  });

  final PayrollPeriod period;
  final NumberFormat money;
  final DateFormat dateFmt;
  final AppLocalizations l10n;
  final ColorScheme scheme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [const Color(0xFF1C2738), const Color(0xFF182231)]
                  : [
                      HrPayrollSoftTones.mistBlue,
                      HrPayrollSoftTones.mistBlueDeep,
                    ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : HrPayrollSoftTones.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                period.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.75)
                      : HrPayrollSoftTones.blueFg,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${dateFmt.format(period.startDate)} – ${dateFmt.format(period.endDate)}',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.5)
                      : HrPayrollSoftTones.blueFg.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                money.format(period.totalNetSalary),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: isDark ? Colors.white : HrPayrollSoftTones.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                l10n.totalNetSalary,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.55)
                      : HrPayrollSoftTones.blueFg.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: HrPayrollBentoTile(
                label: l10n.totalGrossSalary,
                value: money.format(period.totalGrossSalary),
                background: isDark
                    ? scheme.surfaceContainerHigh
                    : HrPayrollSoftTones.mistGray,
                foreground: isDark ? scheme.onSurface : HrPayrollSoftTones.ink,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: HrPayrollBentoTile(
                label: l10n.totalTaxes,
                value: money.format(period.totalTaxes),
                background: isDark
                    ? const Color(0xFF2A2418)
                    : HrPayrollSoftTones.mistAmber,
                foreground: isDark
                    ? const Color(0xFFE8C98A)
                    : HrPayrollSoftTones.amberFg,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: HrPayrollBentoTile(
                label: l10n.totalBonuses,
                value: money.format(period.totalBonuses),
                background: isDark
                    ? const Color(0xFF142820)
                    : HrPayrollSoftTones.mistGreen,
                foreground: isDark
                    ? const Color(0xFF9CCBB3)
                    : HrPayrollSoftTones.greenFg,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: HrPayrollBentoTile(
                label: l10n.totalDeduction,
                value: money.format(period.totalDeduction),
                background: isDark
                    ? const Color(0xFF2A1818)
                    : HrPayrollSoftTones.mistRose,
                foreground: isDark
                    ? const Color(0xFFE0A8A8)
                    : HrPayrollSoftTones.roseFg,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
