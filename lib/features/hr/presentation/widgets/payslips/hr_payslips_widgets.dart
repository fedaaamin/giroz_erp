import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/data/models/payslip_models.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';


class HrPayslipYearHeader extends StatelessWidget {
  const HrPayslipYearHeader({super.key, 
    required this.year,
    required this.onPrev,
    required this.onNext,
  });

  final int year;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onPrev,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Text(
            '$year',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.secondary,
            ),
          ),
        ),
        IconButton(
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}


class HrPayslipMonthFilter extends StatelessWidget {
  const HrPayslipMonthFilter({super.key, 
    required this.selected,
    required this.onChanged,
  });

  final int? selected;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: ChoiceChip(
              label: Text(l10n.all),
              selected: selected == null,
              onSelected: (_) => onChanged(null),
              selectedColor: AppColors.secondary.withValues(alpha: 0.15),
              labelStyle: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: selected == null
                    ? AppColors.secondary
                    : scheme.onSurfaceVariant,
              ),
              side: BorderSide(
                color: selected == null
                    ? AppColors.secondary
                    : scheme.outlineVariant.withValues(alpha: 0.6),
              ),
              showCheckmark: false,
            ),
          ),
          for (var m = 1; m <= 12; m++)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(
                  DateFormat.MMM(locale).format(DateTime(2020, m)),
                ),
                selected: selected == m,
                onSelected: (_) => onChanged(m),
                selectedColor: AppColors.secondary.withValues(alpha: 0.15),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: selected == m
                      ? AppColors.secondary
                      : scheme.onSurfaceVariant,
                ),
                side: BorderSide(
                  color: selected == m
                      ? AppColors.secondary
                      : scheme.outlineVariant.withValues(alpha: 0.6),
                ),
                showCheckmark: false,
              ),
            ),
        ],
      ),
    );
  }
}


class HrPayslipYearlyCard extends StatelessWidget {
  const HrPayslipYearlyCard({super.key, 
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


class HrPayslipYMetric extends StatelessWidget {
  const HrPayslipYMetric({super.key, 
    required this.label,
    required this.value,
    this.small = false,
  });

  final String label;
  final String value;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: small ? 10 : 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: small ? 13 : 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}


class HrPayslipCard extends StatelessWidget {
  const HrPayslipCard({super.key, 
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


class HrPayslipChip extends StatelessWidget {
  const HrPayslipChip({super.key, required this.text, required this.bg, required this.fg});

  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: fg),
      ),
    );
  }
}


class HrPayslipAmt extends StatelessWidget {
  const HrPayslipAmt({super.key, 
    required this.label,
    required this.value,
    required this.scheme,
    this.emphasize = false,
    this.tint,
  });

  final String label;
  final String value;
  final ColorScheme scheme;
  final bool emphasize;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: emphasize ? 18 : 16,
            fontWeight: FontWeight.w800,
            color: tint ?? (emphasize ? AppColors.secondary : null),
          ),
        ),
      ],
    );
  }
}
