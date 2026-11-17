import 'package:flutter/material.dart';

/// Light-tint filter field deco (attendance, employees, shared filters).
InputDecoration hrAttendanceFilterFieldDeco(
  ColorScheme scheme,
  bool isDark, {
  Widget? prefix,
}) {
  return InputDecoration(
    isDense: true,
    filled: true,
    fillColor: isDark
        ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
        : const Color(0xFFE7EEFF),
    prefixIcon: prefix,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: scheme.outlineVariant.withValues(alpha: 0.55),
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: scheme.outlineVariant.withValues(alpha: 0.55),
      ),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  );
}
