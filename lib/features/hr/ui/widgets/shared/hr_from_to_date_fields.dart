import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/shared/hr_date_field.dart';
import 'package:intl/intl.dart';

/// Shared from/to date row for HR filter sheets.
class HrFromToDateFields extends StatelessWidget {
  const HrFromToDateFields({
    super.key,
    required this.fromLabel,
    required this.toLabel,
    required this.fromDate,
    required this.toDate,
    required this.onPickFrom,
    required this.onPickTo,
    required this.decoration,
    this.emptyText = '—',
    this.dateFormat,
    this.labelStyle,
    this.height,
  });

  final String fromLabel;
  final String toLabel;
  final DateTime? fromDate;
  final DateTime? toDate;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;
  final InputDecoration decoration;
  final String emptyText;
  final DateFormat? dateFormat;
  final TextStyle? labelStyle;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: HrDateField(
            label: fromLabel,
            value: fromDate,
            onTap: onPickFrom,
            decoration: decoration,
            emptyText: emptyText,
            dateFormat: dateFormat,
            labelStyle: labelStyle,
            height: height,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: HrDateField(
            label: toLabel,
            value: toDate,
            onTap: onPickTo,
            decoration: decoration,
            emptyText: emptyText,
            dateFormat: dateFormat,
            labelStyle: labelStyle,
            height: height,
          ),
        ),
      ],
    );
  }
}
