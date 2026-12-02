import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

/// Shared modern surface tokens — same values as HR [HrUi].
abstract final class TrackerUi {
  static const radiusLg = 20.0;
  static const radiusMd = 16.0;
  static const radiusSm = 12.0;

  static BoxDecoration glassCard({
    required bool isDark,
    required ColorScheme scheme,
    double radius = radiusLg,
    Color? color,
    Color accent = AppColors.secondary,
  }) {
    if (color != null) {
      return BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: isDark
              ? scheme.outlineVariant.withValues(alpha: 0.28)
              : Colors.white.withValues(alpha: 0.85),
        ),
        boxShadow: softShadow,
      );
    }
    // Same surface as HR [HrEmployeeCard] on Employees page.
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [scheme.surfaceContainerHigh, scheme.surface]
            : [Colors.white, const Color(0xFFF7FAFF)],
      ),
      color: isDark
          ? scheme.surfaceContainerHigh.withValues(alpha: 0.75)
          : Colors.white.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isDark
            ? scheme.outline.withValues(alpha: 0.28)
            : Colors.white,
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF004AC6).withValues(alpha: 0.07),
          blurRadius: 22,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  /// Soft blue wash used by HR metric tiles.
  static BoxDecoration softMetricCard({
    required bool isDark,
    required ColorScheme scheme,
    Color accent = AppColors.secondary,
    double radius = radiusLg,
  }) {
    return BoxDecoration(
      gradient: AppColors.softCardGradient(accent, dark: isDark),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isDark
            ? scheme.outlineVariant.withValues(alpha: 0.28)
            : Colors.white.withValues(alpha: 0.8),
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF004AC6).withValues(alpha: 0.08),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: const Color(0xFF004AC6).withValues(alpha: 0.07),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.03),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static LinearGradient accentWash({
    Color accent = AppColors.secondary,
    bool dark = false,
  }) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        accent.withValues(alpha: dark ? 0.22 : 0.14),
        AppColors.secondaryBright.withValues(alpha: dark ? 0.08 : 0.04),
        dark ? const Color(0xFF18212C) : Colors.white,
      ],
      stops: const [0, 0.45, 1],
    );
  }

  static Widget iconBubble({
    required IconData icon,
    Color? color,
    double size = 40,
  }) {
    final c = color ?? AppColors.secondary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radiusSm),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.withValues(alpha: 0.18), c.withValues(alpha: 0.06)],
        ),
      ),
      child: Icon(icon, size: size * 0.48, color: c),
    );
  }
}
