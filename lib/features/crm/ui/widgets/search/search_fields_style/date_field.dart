import 'package:flutter/material.dart';

class CrmAdvancedSearchDateField extends StatelessWidget {
  const CrmAdvancedSearchDateField({
    super.key,
    required this.value,
    required this.hint,
    required this.fieldDeco,
    required this.onTap,
  });

  final String? value;
  final String hint;
  final InputDecoration Function(String hint) fieldDeco;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: fieldDeco(hint).copyWith(
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Icon(
              Icons.calendar_month_outlined,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 36,
            minHeight: 36,
          ),
        ),
        child: Text(
          value ?? hint,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            color: value == null ? scheme.onSurfaceVariant : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}
