import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/payroll/hr_payroll_soft_tones.dart';

class HrPayrollStatusChip extends StatelessWidget {
  const HrPayrollStatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final tone = _toneFor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: tone.foreground,
        ),
      ),
    );
  }

  static ({Color background, Color foreground}) _toneFor(String status) {
    final key = status.toLowerCase();
    if (key.contains('confirm') || key.contains('paid')) {
      return (
        background: HrPayrollSoftTones.mistGreen,
        foreground: HrPayrollSoftTones.greenFg,
      );
    }
    if (key.contains('reject') || key.contains('cancel')) {
      return (
        background: HrPayrollSoftTones.mistRose,
        foreground: HrPayrollSoftTones.roseFg,
      );
    }
    return (
      background: HrPayrollSoftTones.mistAmber,
      foreground: HrPayrollSoftTones.amberFg,
    );
  }
}
