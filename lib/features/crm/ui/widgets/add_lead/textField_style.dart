// ignore_for_file: file_names

import 'package:flutter/material.dart';

import '../../../../../core/themes/app_colors.dart';

InputDecoration addLeadFieldDecoration(
  BuildContext context, {
  String? hint,
  IconData? icon,
  String? prefixText,
  String? errorText,
}) {
  final scheme = Theme.of(context).colorScheme;
  final errorBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: scheme.error, width: 1.4),
  );

  return InputDecoration(
    hintText: hint,
    errorText: errorText,
    errorMaxLines: 2,
    prefixIcon: icon == null
        ? null
        : Icon(icon, color: scheme.onSurfaceVariant, size: 22),
    prefixText: prefixText == null ? null : '$prefixText ',
    prefixStyle: TextStyle(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
      fontFamily: 'monospace',
    ),
    filled: true,
    fillColor: scheme.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: scheme.outlineVariant),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: scheme.outlineVariant),
    ),
    focusedBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide(color: AppColors.secondary, width: 1.4),
    ),
    errorBorder: errorBorder,
    focusedErrorBorder: errorBorder,
  );
}
