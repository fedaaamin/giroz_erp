import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

InputDecoration taskFieldDecoration(
  BuildContext context, {
  String? hint,
  Widget? suffix,
  bool errorStyle = false,
  Color focusColor = AppColors.secondary,
}) {
  final scheme = Theme.of(context).colorScheme;
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: scheme.surfaceContainerLowest,
    suffixIcon: suffix,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(
        color: errorStyle
            ? AppColors.danger.withValues(alpha: 0.3)
            : scheme.outlineVariant,
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(
        color: errorStyle
            ? AppColors.danger.withValues(alpha: 0.3)
            : scheme.outlineVariant,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(
        color: errorStyle ? AppColors.danger : focusColor,
        width: 1.5,
      ),
    ),
  );
}
