import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Single labeled date tap field for HR filter sheets.
class HrDateField extends StatelessWidget {
  const HrDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    required this.decoration,
    this.emptyText = '—',
    this.dateFormat,
    this.labelStyle,
    this.height,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final InputDecoration decoration;
  final String emptyText;
  final DateFormat? dateFormat;
  final TextStyle? labelStyle;
  final double? height;

  static final DateFormat _defaultDateFormat = DateFormat('yyyy-MM-dd');

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final format = dateFormat ?? _defaultDateFormat;
    final text = value == null ? '' : format.format(value!);

    final field = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: decoration,
        child: Text(
          text.isEmpty ? emptyText : text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: text.isEmpty ? FontWeight.w400 : FontWeight.w600,
            color: text.isEmpty ? scheme.onSurfaceVariant : scheme.onSurface,
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style:
              labelStyle ??
              TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 6),
        if (height != null) SizedBox(height: height, child: field) else field,
      ],
    );
  }
}
