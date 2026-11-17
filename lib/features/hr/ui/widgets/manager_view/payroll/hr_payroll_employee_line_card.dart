import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/payroll/payroll.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/payroll/hr_payroll_bento_tile.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/payroll/hr_payroll_chip_metric.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/payroll/hr_payroll_soft_tones.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/payroll/hr_payroll_status_chip.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPayrollEmployeeLineCard extends StatelessWidget {
  const HrPayrollEmployeeLineCard({
    super.key,
    required this.line,
    required this.money,
    required this.l10n,
    required this.isDark,
    required this.scheme,
  });

  final PayrollEmployeeLine line;
  final NumberFormat money;
  final AppLocalizations l10n;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final hasBank =
        line.issuedBankName.isNotEmpty || line.accountNumber.isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : HrPayrollSoftTones.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : HrPayrollSoftTones.border,
        ),
        boxShadow: isDark ? null : HrPayrollSoftTones.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: isDark
                    ? HrPayrollSoftTones.blueFg.withValues(alpha: 0.2)
                    : HrPayrollSoftTones.mistBlue,
                child: Text(
                  _initials(line.employeeName),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white70 : HrPayrollSoftTones.blueFg,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.employeeName,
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
                    const SizedBox(height: 3),
                    Text(
                      money.format(line.netSalary),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? scheme.onSurface
                            : HrPayrollSoftTones.ink,
                      ),
                    ),
                  ],
                ),
              ),
              if (line.paymentStatus.isNotEmpty)
                HrPayrollStatusChip(status: line.paymentStatus),
            ],
          ),
          if (hasBank) ...[
            const SizedBox(height: 8),
            Text(
              [
                if (line.issuedBankName.isNotEmpty) line.issuedBankName,
                if (line.accountNumber.isNotEmpty) line.accountNumber,
              ].join('  ·  '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: HrPayrollBentoTile(
                  label: l10n.grossSalary,
                  value: money.format(line.grossSalary),
                  background: isDark
                      ? HrPayrollSoftTones.blueFg.withValues(alpha: 0.14)
                      : HrPayrollSoftTones.mistBlue,
                  foreground: isDark
                      ? Colors.white70
                      : HrPayrollSoftTones.blueFg,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: HrPayrollBentoTile(
                  label: l10n.taxes,
                  value: money.format(line.taxes),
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
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: HrPayrollBentoTile(
                  label: l10n.bonus,
                  value: money.format(line.bonus),
                  background: isDark
                      ? const Color(0xFF142820)
                      : HrPayrollSoftTones.mistGreen,
                  foreground: isDark
                      ? const Color(0xFF9CCBB3)
                      : HrPayrollSoftTones.greenFg,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: HrPayrollBentoTile(
                  label: l10n.deductions,
                  value: money.format(line.deduction),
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
          const SizedBox(height: 10),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              HrPayrollChipMetric(
                label: l10n.totalLoans,
                value: money.format(line.totalLoans),
                background: isDark
                    ? scheme.surface
                    : HrPayrollSoftTones.mistGray,
                foreground:
                    isDark ? scheme.onSurface : HrPayrollSoftTones.ink,
              ),
              HrPayrollChipMetric(
                label: l10n.paidLoans,
                value: money.format(line.paidLoans),
                background: isDark
                    ? HrPayrollSoftTones.greenFg.withValues(alpha: 0.16)
                    : HrPayrollSoftTones.mistGreen,
                foreground: isDark
                    ? const Color(0xFF9CCBB3)
                    : HrPayrollSoftTones.greenFg,
              ),
              if (line.unpaidLoans > 0)
                HrPayrollChipMetric(
                  label: l10n.unpaidLoans,
                  value: money.format(line.unpaidLoans),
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
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
