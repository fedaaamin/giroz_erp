import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr/domain/entities/payroll.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';


class HrPayrollPeriodSummaryCard extends StatelessWidget {
  const HrPayrollPeriodSummaryCard({super.key, 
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
          _row(l10n.startDate, dateFmt.format(period.startDate)),
          _row(l10n.endDate, dateFmt.format(period.endDate)),
          _row(l10n.cycleType, period.cycleType),
          const Divider(height: 18),
          _row(l10n.totalGrossSalary, money.format(period.totalGrossSalary)),
          _row(l10n.totalNetSalary, money.format(period.totalNetSalary)),
          _row(l10n.totalTaxes, money.format(period.totalTaxes)),
          _row(l10n.totalBonuses, money.format(period.totalBonuses)),
          _row(l10n.totalDeduction, money.format(period.totalDeduction)),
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

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            v,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F6A6A),
            ),
          ),
        ],
      ),
    );
  }
}


class HrPayrollEmployeeLineCard extends StatelessWidget {
  const HrPayrollEmployeeLineCard({super.key, 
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
          _mini(l10n.grossSalary, money.format(line.grossSalary)),
          _mini(l10n.taxes, money.format(line.taxes)),
          _mini(l10n.bonus, money.format(line.bonus)),
          _mini(l10n.deductions, money.format(line.deduction)),
          _mini(l10n.insurance, money.format(line.insurance)),
          _mini(l10n.benefit, money.format(line.benefit)),
          _mini(l10n.netSalary, money.format(line.netSalary), bold: true),
          _mini(l10n.totalLoans, money.format(line.totalLoans)),
          _mini(l10n.paymentStatus, line.paymentStatus),
        ],
      ),
    );
  }

  Widget _mini(String k, String v, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 3, bottom: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              style: TextStyle(
                fontSize: 12,
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            v,
            style: TextStyle(
              fontSize: 12,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: bold ? AppColors.secondary : null,
            ),
          ),
        ],
      ),
    );
  }
}


class HrEditLineSheet extends StatefulWidget {
  const HrEditLineSheet({super.key, required this.line});

  final PayrollEmployeeLine line;

  @override
  State<HrEditLineSheet> createState() => _HrEditLineSheetState();
}


class _HrEditLineSheetState extends State<HrEditLineSheet> {
  late final TextEditingController _bonus;
  late final TextEditingController _deduction;
  late final TextEditingController _benefit;
  late final TextEditingController _insurance;

  @override
  void initState() {
    super.initState();
    _bonus = TextEditingController(text: '${widget.line.bonus}');
    _deduction = TextEditingController(text: '${widget.line.deduction}');
    _benefit = TextEditingController(text: '${widget.line.benefit}');
    _insurance = TextEditingController(text: '${widget.line.insurance}');
  }

  @override
  void dispose() {
    _bonus.dispose();
    _deduction.dispose();
    _benefit.dispose();
    _insurance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${l10n.edit} — ${widget.line.employeeName}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          _numField(l10n.bonus, _bonus),
          _numField(l10n.deductions, _deduction),
          _numField(l10n.benefit, _benefit),
          _numField(l10n.insurance, _insurance),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              final bonus = double.tryParse(_bonus.text.trim()) ?? widget.line.bonus;
              final ded =
                  double.tryParse(_deduction.text.trim()) ?? widget.line.deduction;
              final benefit =
                  double.tryParse(_benefit.text.trim()) ?? widget.line.benefit;
              final insurance =
                  double.tryParse(_insurance.text.trim()) ?? widget.line.insurance;
              final net = widget.line.grossSalary -
                  widget.line.taxes +
                  bonus -
                  ded -
                  insurance +
                  benefit -
                  widget.line.totalLoans;
              Navigator.pop(
                context,
                widget.line.copyWith(
                  bonus: bonus,
                  deduction: ded,
                  benefit: benefit,
                  insurance: insurance,
                  netSalary: net,
                ),
              );
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  Widget _numField(String label, TextEditingController c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
        ],
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
