import 'package:flutter/material.dart';

InputDecoration salesDetailsFieldDeco(BuildContext context, {String? hint}) {
  final scheme = Theme.of(context).colorScheme;
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(
      color: scheme.outlineVariant.withValues(alpha: 0.45),
    ),
  );

  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: isDark ? scheme.surfaceContainerLow : Colors.white,
    border: border,
    enabledBorder: border,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );
}

class SalesDetailsSectionLabel extends StatelessWidget {
  const SalesDetailsSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
