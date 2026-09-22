import 'package:flutter/material.dart';

InputDecoration tasksSearchFieldDeco(BuildContext context, String hint) {
  final scheme = Theme.of(context).colorScheme;
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(
      color: scheme.outlineVariant.withValues(alpha: 0.55),
    ),
  );

  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: isDark ? scheme.surfaceContainerLowest : Colors.white,
    border: border,
    enabledBorder: border,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );
}
