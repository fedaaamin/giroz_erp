import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/dashboard/filter/sales_filter_chips.dart';

class SalesFilterDateBox extends StatelessWidget {
  const SalesFilterDateBox({
    super.key,
    required this.label,
    required this.value,
    required this.hint,
    required this.softFill,
    required this.onChanged,
  });

  final String label;
  final DateTime? value;
  final String hint;
  final Color softFill;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasValue = value != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalesFilterSectionTitle(label),
        const SizedBox(height: 10),
        Material(
          color: softFill,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: () => _pickDate(context),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Text(
                hasValue ? _formatDate(value!) : hint,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: hasValue ? scheme.onSurface : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    onChanged(picked);
  }
}

String _formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
