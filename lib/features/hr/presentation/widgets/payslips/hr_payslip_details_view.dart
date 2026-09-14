import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/presentation/cubits/payslip_detail_cubit.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/payslips/hr_payslip_details_widgets.dart';


class HrPayslipDetailsView extends StatelessWidget {
  const HrPayslipDetailsView({super.key});

  static final _money = NumberFormat('#,##0.##');
  static final _date = DateFormat('d MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? scheme.surface : const Color(0xFFF3F6FB),
      appBar: AppBar(
        backgroundColor: isDark ? scheme.surface : Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          l10n.payslipDetails,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: isDark ? scheme.onSurface : AppColors.secondary,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<PayslipDetailCubit, PayslipDetailState>(
        builder: (context, state) {
          if (state.isLoading && state.detail == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.hasError && state.detail == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.errorMessage ?? l10n.errorGeneric),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () =>
                        context.read<PayslipDetailCubit>().reload(),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }

          final d = state.detail;
          if (d == null) {
            return Center(child: Text(l10n.noPayslipsFound));
          }

          return RefreshIndicator(
            onRefresh: () => context.read<PayslipDetailCubit>().reload(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                HrPayslipHeroCard(detail: d, money: _money, dateFmt: _date, l10n: l10n),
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
                            : _money.format(d.overtimeHours),
                      ),
                      if (d.overtimeAmount != null)
                        HrPayslipStatPill(
                          label: l10n.overtimePay,
                          value: _money.format(d.overtimeAmount),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Quick highlight: bonus + deduction totals
                Row(
                  children: [
                    Expanded(
                      child: HrPayslipHighlightStat(
                        label: l10n.totalBonus,
                        value: _money.format(d.resolvedTotalBonus),
                        color: const Color(0xFF2E7D32),
                        bg: const Color(0xFFE8F5E9),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: HrPayslipHighlightStat(
                        label: l10n.totalDeductions,
                        value: _money.format(d.resolvedTotalDeductions),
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
                        HrPayslipRowKV(label: l10n.employee, value: d.employeeName!),
                      if ((d.department ?? '').isNotEmpty)
                        HrPayslipRowKV(label: l10n.department, value: d.department!),
                      if ((d.currency ?? '').isNotEmpty)
                        HrPayslipRowKV(label: l10n.currency, value: d.currency!),
                      HrPayslipRowKV(
                        label: l10n.basicSalary,
                        value: _money.format(d.basicSalary ?? 0),
                      ),
                      HrPayslipRowKV(
                        label: l10n.grossSalary,
                        value: _money.format(d.grossSalary ?? 0),
                      ),
                      HrPayslipRowKV(
                        label: l10n.totalBonus,
                        value: _money.format(d.resolvedTotalBonus),
                      ),
                      HrPayslipRowKV(
                        label: l10n.totalDeductions,
                        value: _money.format(d.resolvedTotalDeductions),
                      ),
                      HrPayslipRowKV(
                        label: l10n.taxes,
                        value: _money.format(d.taxes ?? 0),
                      ),
                      HrPayslipRowKV(
                        label: l10n.insurance,
                        value: _money.format(d.insuranceAmount ?? 0),
                      ),
                      HrPayslipRowKV(
                        label: l10n.loanDeduction,
                        value: _money.format(d.loanDeduction ?? 0),
                      ),
                      HrPayslipRowKV(
                        label: l10n.remainingLoan,
                        value: _money.format(d.remainingLoanAmount ?? 0),
                      ),
                      if (d.overtimeAmount != null)
                        HrPayslipRowKV(
                          label: l10n.overtimePay,
                          value: _money.format(d.overtimeAmount),
                        ),
                      const Divider(height: 20),
                      HrPayslipRowKV(
                        label: l10n.netSalary,
                        value: _money.format(d.netSalary ?? 0),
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
                          value: _money.format(d.resolvedTotalBonus),
                        )
                      : Column(
                          children: [
                            HrPayslipComponentsList(
                              items: d.bonusItems,
                              money: _money,
                              positive: true,
                            ),
                            const Divider(height: 20),
                            HrPayslipRowKV(
                              label: l10n.totalBonus,
                              value: _money.format(d.resolvedTotalBonus),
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
                                value: _money.format(d.taxes),
                              ),
                            if ((d.insuranceAmount ?? 0) > 0)
                              HrPayslipRowKV(
                                label: l10n.insurance,
                                value: _money.format(d.insuranceAmount),
                              ),
                            if ((d.loanDeduction ?? 0) > 0)
                              HrPayslipRowKV(
                                label: l10n.loanDeduction,
                                value: _money.format(d.loanDeduction),
                              ),
                            HrPayslipRowKV(
                              label: l10n.totalDeductions,
                              value: _money.format(d.resolvedTotalDeductions),
                              bold: true,
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            HrPayslipComponentsList(
                              items: d.deductions,
                              money: _money,
                              positive: false,
                            ),
                            const Divider(height: 20),
                            HrPayslipRowKV(
                              label: l10n.totalDeductions,
                              value: _money.format(d.resolvedTotalDeductions),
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
                      money: _money,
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
            ),
          );
        },
      ),
    );
  }
}
