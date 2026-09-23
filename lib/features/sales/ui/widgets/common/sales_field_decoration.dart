import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

InputDecoration salesFieldDecoration(
  BuildContext context, {
  String? hint,
  double radius = 14,
}) {
  final scheme = Theme.of(context).colorScheme;
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(radius),
    borderSide: BorderSide(
      color: scheme.outlineVariant.withValues(alpha: 0.5),
    ),
  );

  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: isDark ? scheme.surfaceContainerLowest : Colors.white,
    border: border,
    enabledBorder: border,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: const BorderSide(color: AppColors.secondary, width: 1.6),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  );
}
