import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

Color parseTaskApiColor(String raw, {Color fallback = AppColors.secondary}) {
  final text = raw.trim();
  if (text.isEmpty) return fallback;

  var hex = text;
  if (hex.startsWith('#')) hex = hex.substring(1);
  if (hex.length == 6) hex = 'FF$hex';
  if (hex.length != 8) return fallback;

  final value = int.tryParse(hex, radix: 16);
  if (value == null) return fallback;
  return Color(value);
}
