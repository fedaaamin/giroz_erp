import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

/// Tracker colors = app [AppColors] only (no separate palette).
///
/// [dark] is synced by `TrackerHubPage` from the active theme.
abstract final class TrackerColors {
  static bool dark = false;

  static const Color fill = AppColors.secondary;
  static const Color fillDeep = Color(0xFF00418F);
  static const Color fillMid = AppColors.secondaryBright;

  static const Color accent = AppColors.accentAmber;
  static const Color success = AppColors.accentGreen;
  static const Color warning = AppColors.accentAmber;
  static const Color danger = AppColors.danger;
  static const Color info = AppColors.secondaryBright;
  static const Color textOnPrimary = Colors.white;

  static Color get primary => dark ? AppColors.secondaryBright : AppColors.secondary;
  static Color get primarySoft =>
      dark ? const Color(0xFF1B2A44) : AppColors.backgroundDeep;
  static Color get accentSoft =>
      dark ? const Color(0xFF3A2E12) : const Color(0xFFFFF6DE);
  static Color get successSoft =>
      dark ? const Color(0xFF12352A) : const Color(0xFFE4F7EF);
  static Color get warningSoft =>
      dark ? const Color(0xFF3A2410) : const Color(0xFFFFF6DE);
  static Color get dangerSoft =>
      dark ? const Color(0xFF3A1614) : const Color(0xFFFEECEB);
  static Color get infoSoft =>
      dark ? const Color(0xFF13233A) : AppColors.backgroundDeep;
  static Color get surface =>
      dark ? const Color(0xFF101821) : AppColors.background;
  static Color get card => dark ? const Color(0xFF18212C) : Colors.white;
  static Color get text => dark ? const Color(0xFFE8EEF5) : AppColors.onSurface;
  static Color get textMuted =>
      dark ? const Color(0xFF9AA7B8) : AppColors.onSurfaceVariant;
  static Color get border =>
      dark ? const Color(0xFF2A3644) : AppColors.outlineVariant;
}
