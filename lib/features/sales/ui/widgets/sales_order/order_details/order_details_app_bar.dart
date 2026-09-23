import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class OrderDetailsAppBar extends StatelessWidget {
  const OrderDetailsAppBar({
    super.key,
    required this.title,
    this.onHome,
    this.homeTooltip,
  });

  final String title;
  final VoidCallback? onHome;
  final String? homeTooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      bottom: false,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: (isDark ? scheme.surface : const Color(0xFFF8F9FF))
              .withValues(alpha: 0.85),
          border: Border(
            bottom: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.secondary,
              ),
            ),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
            ),
            IconButton(
              tooltip: homeTooltip,
              onPressed: () {
                if (onHome != null) {
                  Navigator.of(context).pop();
                  onHome!();
                } else {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
              icon: Icon(
                Icons.home_outlined,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
