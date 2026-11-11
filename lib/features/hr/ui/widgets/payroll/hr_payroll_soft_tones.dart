import 'package:flutter/material.dart';

abstract final class HrPayrollSoftTones {
  static const Color canvas = Color(0xFFF6F8FB);
  static const Color card = Color(0xFFFFFFF8);
  static const Color border = Color(0xFFE9EEF5);
  static const Color mistBlue = Color(0xFFEEF3FA);
  static const Color mistBlueDeep = Color(0xFFDFE8F5);
  static const Color blueFg = Color(0xFF4A6FA5);
  static const Color mistAmber = Color(0xFFF8F3E8);
  static const Color amberFg = Color(0xFF9A7B45);
  static const Color mistGreen = Color(0xFFECF6F1);
  static const Color greenFg = Color(0xFF4F8A6E);
  static const Color mistRose = Color(0xFFF8EEEE);
  static const Color roseFg = Color(0xFFA56A6A);
  static const Color mistGray = Color(0xFFF3F5F8);
  static const Color ink = Color(0xFF3A4658);
  static const Color mistLatest = Color(0xFFF0EAF8);
  static const Color latestFg = Color(0xFF6B4FA0);
  static const Color latestBorder = Color(0xFFD5C6EB);

  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: const Color(0xFF8FA3BF).withValues(alpha: 0.06),
      blurRadius: 18,
      offset: const Offset(0, 8),
    ),
  ];
}
