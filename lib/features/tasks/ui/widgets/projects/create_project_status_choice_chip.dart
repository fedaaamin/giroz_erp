import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class CreateProjectStatusChoiceChip extends StatelessWidget {
  const CreateProjectStatusChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = selected
        ? AppColors.secondary
        : (isDark
              ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
              : const Color(0xFFE7EEFF));
    final foreground = selected
        ? Colors.white
        : (isDark ? scheme.onSurface : AppColors.onSurface);
    final border = selected
        ? AppColors.secondary
        : scheme.outlineVariant.withValues(alpha: 0.55);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check_rounded, size: 14, color: Colors.white),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
