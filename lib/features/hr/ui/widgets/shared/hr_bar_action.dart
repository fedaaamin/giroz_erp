import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class HrBarAction extends StatelessWidget {
  const HrBarAction({
    super.key,
    required this.active,
    required this.tooltip,
    required this.onTap,
    required this.icon,
    this.showBadge = false,
  });

  final bool active;
  final String tooltip;
  final VoidCallback onTap;
  final IconData icon;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 6),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: active
              ? AppColors.secondary.withValues(alpha: 0.14)
              : (isDark
                    ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
                    : const Color(0xFFEFF4FF)),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: Badge(
                  isLabelVisible: showBadge,
                  smallSize: 8,
                  backgroundColor: AppColors.accentGreen,
                  child: Icon(
                    icon,
                    size: 22,
                    color: active
                        ? AppColors.secondary
                        : (isDark ? scheme.onSurface : AppColors.secondary),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
