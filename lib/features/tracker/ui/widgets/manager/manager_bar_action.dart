import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

/// Rounded icon action — same chrome as HR module app-bar buttons.
class ManagerBarAction extends StatelessWidget {
  const ManagerBarAction({
    super.key,
    required this.tooltip,
    required this.onTap,
    required this.icon,
    this.enabled = true,
  });

  final String tooltip;
  final VoidCallback? onTap;
  final IconData icon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 6),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: isDark
              ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
              : const Color(0xFFEFF4FF),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                icon,
                size: 22,
                color: enabled
                    ? (isDark ? scheme.onSurface : AppColors.secondary)
                    : (isDark
                          ? scheme.onSurface.withValues(alpha: 0.35)
                          : AppColors.onSurfaceVariant.withValues(alpha: 0.45)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
