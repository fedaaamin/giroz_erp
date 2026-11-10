import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class ManagerKpiSectionTitle extends StatelessWidget {
  const ManagerKpiSectionTitle({
    super.key,
    required this.title,
    required this.isDark,
    required this.scheme,
  });

  final String title;
  final bool isDark;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: isDark ? scheme.onSurface : AppColors.secondary,
        ),
      ),
    );
  }
}
