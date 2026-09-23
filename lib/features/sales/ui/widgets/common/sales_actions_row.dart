import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class SalesActionsRow extends StatelessWidget {
  const SalesActionsRow({
    super.key,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimary,
    required this.onSecondary,
    this.primaryFirst = true,
    this.uppercase = true,
  });

  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;
  final bool primaryFirst;
  final bool uppercase;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final primary = SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: onPrimary,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          uppercase ? primaryLabel.toUpperCase() : primaryLabel,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );

    final secondary = SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: onSecondary,
        style: FilledButton.styleFrom(
          backgroundColor: isDark
              ? scheme.surfaceContainerHigh
              : const Color(0xFFE9E7EF),
          foregroundColor: scheme.onSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          uppercase ? secondaryLabel.toUpperCase() : secondaryLabel,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );

    return Row(
      children: [
        Expanded(child: primaryFirst ? primary : secondary),
        const SizedBox(width: 12),
        Expanded(child: primaryFirst ? secondary : primary),
      ],
    );
  }
}
