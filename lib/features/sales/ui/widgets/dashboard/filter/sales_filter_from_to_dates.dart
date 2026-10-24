import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/filter/sales_filter_date_box.dart';

class SalesFilterFromToDates extends StatelessWidget {
  const SalesFilterFromToDates({
    super.key,
    required this.fromLabel,
    required this.toLabel,
    required this.hint,
    required this.fromDate,
    required this.toDate,
    required this.softFill,
    required this.onFromChanged,
    required this.onToChanged,
  });

  final String fromLabel;
  final String toLabel;
  final String hint;
  final DateTime? fromDate;
  final DateTime? toDate;
  final Color softFill;
  final ValueChanged<DateTime> onFromChanged;
  final ValueChanged<DateTime> onToChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SalesFilterDateBox(
            label: fromLabel,
            value: fromDate,
            hint: hint,
            softFill: softFill,
            onChanged: onFromChanged,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SalesFilterDateBox(
            label: toLabel,
            value: toDate,
            hint: hint,
            softFill: softFill,
            onChanged: onToChanged,
          ),
        ),
      ],
    );
  }
}
