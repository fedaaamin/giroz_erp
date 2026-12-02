import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';

/// Read-only field that opens a picker when tapped.
class ManagerPickerField extends StatelessWidget {
  const ManagerPickerField({
    super.key,
    required this.label,
    required this.hint,
    required this.onTap,
    this.valueText,
    this.trailingIcon = Icons.arrow_drop_down,
  });

  final String label;
  final String hint;
  final String? valueText;
  final VoidCallback onTap;
  final IconData trailingIcon;

  @override
  Widget build(BuildContext context) {
    final hasValue = valueText != null && valueText!.isNotEmpty;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: Icon(trailingIcon),
        ),
        child: Text(
          hasValue ? valueText! : hint,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 16,
            color: hasValue ? TrackerColors.text : TrackerColors.textMuted,
          ),
        ),
      ),
    );
  }
}
