import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giroz_erp/features/hr/domain/entities/payroll.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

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
              final bonus =
                  double.tryParse(_bonus.text.trim()) ?? widget.line.bonus;
              final ded = double.tryParse(_deduction.text.trim()) ??
                  widget.line.deduction;
              final benefit = double.tryParse(_benefit.text.trim()) ??
                  widget.line.benefit;
              final insurance = double.tryParse(_insurance.text.trim()) ??
                  widget.line.insurance;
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
