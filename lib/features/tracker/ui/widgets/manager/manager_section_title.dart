import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class ManagerSectionTitle extends StatelessWidget {
  const ManagerSectionTitle(this.text, {super.key, this.fontSize = 16});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: fontSize,
        color: isDark ? scheme.onSurface : AppColors.onSurface,
      ),
    );
  }
}
