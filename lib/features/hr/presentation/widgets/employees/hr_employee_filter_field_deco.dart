import 'package:flutter/material.dart';

InputDecoration hrEmployeeFilterFieldDeco(
  ColorScheme scheme,
  bool isDark, {
  Widget? prefix,
}) {
  return InputDecoration(
    filled: true,
    fillColor: isDark
        ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
        : const Color(0xFFEFF4FF),
    prefixIcon: prefix,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
      ),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  );
}
