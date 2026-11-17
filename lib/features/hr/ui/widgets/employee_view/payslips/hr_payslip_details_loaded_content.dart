import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/data/models/payroll/payslip_models.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_components_list.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_hero_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_highlight_stat.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_row_kv.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_section_card.dart';
import 'package:giroz_erp/features/hr/ui/widgets/employee_view/payslips/hr_payslip_stat_pill.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrPayslipDetailsLoadedContent extends StatelessWidget {
  const HrPayslipDetailsLoadedContent({
    super.key,
    required this.detail,
    required this.money,
    required this.dateFmt,
    required this.l10n,
    required this.isDark,
    required this.scheme,
  });

  final PayslipDetailModel detail;
  final NumberFormat money;
  final DateFormat dateFmt;
  final AppLocalizations l10n;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final d = detail;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        HrPayslipHeroCard(
          detail: d,
          money: money,
          dateFmt: dateFmt,
          l10n: l10n,
        ),
        const SizedBox(height: 14),
        HrPayslipSectionCard(
          title: l10n.attendanceSummary,
          isDark: isDark,
          scheme: scheme,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              HrPayslipStatPill(
                label: l10n.workingDays,
                value: '${d.workingDays ?? '—'}',
              ),
              HrPayslipStatPill(
                label: l10n.presentDays,
                value: '${d.presentDays ?? '—'}',
              ),
              HrPayslipStatPill(
                label: l10n.absentDays,
                value: '${d.absentDays ?? '—'}',
              ),
              HrPayslipStatPill(
                label: l10n.overtimeHours,
                value: d.overtimeHours == null
                    ? '—'
                    : money.format(d.overtimeHours),
              ),
              if (d.overtimeAmount != null)
                HrPayslipStatPill(
                  label: l10n.overtimePay,
                  value: money.format(d.overtimeAmount),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: HrPayslipHighlightStat(
                label: l10n.totalBonus,
                value: money.format(d.resolvedTotalBonus),
                color: const Color(0xFF2E7D32),
                bg: const Color(0xFFE8F5E9),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: HrPayslipHighlightStat(
                label: l10n.totalDeductions,
                value: money.format(d.resolvedTotalDeductions),
                color: const Color(0xFFC62828),
                bg: const Color(0xFFFFEBEE),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        HrPayslipSectionCard(
          title: l10n.salaryBreakdown,
          isDark: isDark,
          scheme: scheme,
          child: Column(
            children: [
              if ((d.employeeName ?? '').isNotEmpty)
                HrPayslipRowKV(
                  label: l10n.employee,
                  value: d.employeeName!,
                ),
              if ((d.department ?? '').isNotEmpty)
                HrPayslipRowKV(
                  label: l10n.department,
                  value: d.department!,
                ),
              if ((d.currency ?? '').isNotEmpty)
                HrPayslipRowKV(
                  label: l10n.currency,
                  value: d.currency!,
                ),
              HrPayslipRowKV(
                label: l10n.basicSalary,
                value: money.format(d.basicSalary ?? 0),
              ),
              HrPayslipRowKV(
                label: l10n.grossSalary,
                value: money.format(d.grossSalary ?? 0),
              ),
              HrPayslipRowKV(
                label: l10n.totalBonus,
                value: money.format(d.resolvedTotalBonus),
              ),
              HrPayslipRowKV(
                label: l10n.totalDeductions,
                value: money.format(d.resolvedTotalDeductions),
              ),
              HrPayslipRowKV(
                label: l10n.taxes,
                value: money.format(d.taxes ?? 0),
              ),
              HrPayslipRowKV(
                label: l10n.insurance,
                value: money.format(d.insuranceAmount ?? 0),
              ),
              HrPayslipRowKV(
                label: l10n.loanDeduction,
                value: money.format(d.loanDeduction ?? 0),
              ),
              HrPayslipRowKV(
                label: l10n.remainingLoan,
                value: money.format(d.remainingLoanAmount ?? 0),
              ),
              if (d.overtimeAmount != null)
                HrPayslipRowKV(
                  label: l10n.overtimePay,
                  value: money.format(d.overtimeAmount),
                ),
              const Divider(height: 20),
              HrPayslipRowKV(
                label: l10n.netSalary,
                value: money.format(d.netSalary ?? 0),
                bold: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        HrPayslipSectionCard(
          title: l10n.bonuses,
          isDark: isDark,
          scheme: scheme,
          child: d.bonusItems.isEmpty
              ? HrPayslipRowKV(
                  label: l10n.totalBonus,
                  value: money.format(d.resolvedTotalBonus),
                )
              : Column(
                  children: [
                    HrPayslipComponentsList(
                      items: d.bonusItems,
                      money: money,
                      positive: true,
                    ),
                    const Divider(height: 20),
                    HrPayslipRowKV(
                      label: l10n.totalBonus,
                      value: money.format(d.resolvedTotalBonus),
                      bold: true,
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        HrPayslipSectionCard(
          title: l10n.deductions,
          isDark: isDark,
          scheme: scheme,
          child: d.deductions.isEmpty
              ? Column(
                  children: [
                    if ((d.taxes ?? 0) > 0)
                      HrPayslipRowKV(
                        label: l10n.taxes,
                        value: money.format(d.taxes),
                      ),
                    if ((d.insuranceAmount ?? 0) > 0)
                      HrPayslipRowKV(
                        label: l10n.insurance,
                        value: money.format(d.insuranceAmount),
                      ),
                    if ((d.loanDeduction ?? 0) > 0)
                      HrPayslipRowKV(
                        label: l10n.loanDeduction,
                        value: money.format(d.loanDeduction),
                      ),
                    HrPayslipRowKV(
                      label: l10n.totalDeductions,
                      value: money.format(d.resolvedTotalDeductions),
                      bold: true,
                    ),
                  ],
                )
              : Column(
                  children: [
                    HrPayslipComponentsList(
                      items: d.deductions,
                      money: money,
                      positive: false,
                    ),
                    const Divider(height: 20),
                    HrPayslipRowKV(
                      label: l10n.totalDeductions,
                      value: money.format(d.resolvedTotalDeductions),
                      bold: true,
                    ),
                  ],
                ),
        ),
        if (d.otherEarnings.isNotEmpty) ...[
          const SizedBox(height: 12),
          HrPayslipSectionCard(
            title: l10n.otherEarnings,
            isDark: isDark,
            scheme: scheme,
            child: HrPayslipComponentsList(
              items: d.otherEarnings,
              money: money,
              positive: true,
            ),
          ),
        ],
        if ((d.notes ?? '').trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          HrPayslipSectionCard(
            title: l10n.notes,
            isDark: isDark,
            scheme: scheme,
            child: Text(
              d.notes!.trim(),
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ],
    );
  }
}
