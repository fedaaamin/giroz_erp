import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

Color? tryParseTaskApiColor(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return null;

  var hex = text;
  if (hex.startsWith('#')) hex = hex.substring(1);
  if (hex.length == 6) hex = 'FF$hex';
  if (hex.length != 8) return null;

  final value = int.tryParse(hex, radix: 16);
  if (value == null) return null;
  return Color(value);
}

Color parseTaskApiColor(String raw, {Color fallback = AppColors.secondary}) {
  return tryParseTaskApiColor(raw) ?? fallback;
}
