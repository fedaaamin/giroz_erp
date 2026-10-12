import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color secondary = Color(0xFF0058BE);
  static const Color secondaryBright = Color(0xFF2170E4);
  static const Color background = Color(0xFFF4F7FC);
  static const Color backgroundDeep = Color(0xFFE8F0FA);
  static const Color onSurface = Color(0xFF0B1C30);
  static const Color onSurfaceVariant = Color(0xFF5A6270);
  static const Color outlineVariant = Color(0xFFD5DBE5);
  static const Color accentGreen = Color(0xFF009668);
  static const Color accentAmber = Color(0xFFE8A317);
  static const Color danger = Color.fromARGB(255, 231, 81, 81);
  static const Color logoDarkBackground = Colors.black;
  static const Color glassLight = Color(0xE6F4F7FC);
  static const Color glassDark = Color(0xCC1C2430);

  static Color logoBackground(Brightness brightness) {
    return brightness == Brightness.dark
        ? logoDarkBackground
        : background;
  }

  static LinearGradient scaffoldGradient(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF151D28), Color(0xFF101821), Color(0xFF0C131C)],
        stops: [0, 0.45, 1],
      );
    }
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFF9FBFF), Color(0xFFF1F6FD), Color(0xFFE7F0FA)],
      stops: [0, 0.5, 1],
    );
  }

  static LinearGradient softCardGradient(Color accent, {bool dark = false}) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        accent.withValues(alpha: dark ? 0.18 : 0.12),
        accent.withValues(alpha: dark ? 0.06 : 0.03),
        dark ? const Color(0xFF18212C) : background,
      ],
      stops: const [0, 0.45, 1],
    );
  }
}
