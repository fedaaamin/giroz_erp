import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Shared layout tokens for feature UI cards and lists.
abstract final class AppUi {
  static const double pagePadding = 16;
  static const double cardRadius = 14;
  static const double chipRadius = 12;
  static const EdgeInsets cardPadding = EdgeInsets.all(14);
  static const EdgeInsets pageInsets = EdgeInsets.all(pagePadding);

  static BorderRadius get cardBorderRadius =>
      BorderRadius.circular(cardRadius);

  static BoxDecoration cardDecoration(
    ColorScheme scheme, {
    required bool isDark,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: isDark ? scheme.surfaceContainerLow : scheme.surfaceContainerLowest,
      borderRadius: cardBorderRadius,
      border: Border.all(
        color: borderColor ??
            scheme.outlineVariant.withValues(alpha: 0.75),
      ),
    );
  }

  static BoxDecoration softAccentCard(ColorScheme scheme, {required bool isDark}) {
    return BoxDecoration(
      gradient: AppColors.softCardGradient(
        AppColors.secondary,
        dark: isDark,
      ),
      borderRadius: cardBorderRadius,
      border: Border.all(
        color: scheme.outlineVariant.withValues(alpha: 0.55),
      ),
    );
  }
}
