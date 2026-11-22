import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class TaskProjectMetaChip extends StatelessWidget {
  const TaskProjectMetaChip({
    super.key,
    required this.icon,
    required this.label,
    this.onLightSurface = false,
  });

  final IconData icon;
  final String label;
  final bool onLightSurface;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bg;
    final Color fg;
    if (onLightSurface) {
      bg = Colors.white.withValues(alpha: 0.18);
      fg = Colors.white;
    } else if (isDark) {
      bg = scheme.surface.withValues(alpha: 0.45);
      fg = scheme.onSurface;
    } else {
      bg = const Color(0xFFF0F4FA);
      fg = AppColors.onSurface;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: bg,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: onLightSurface
                ? Colors.white
                : (isDark ? scheme.onSurfaceVariant : AppColors.secondary),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
