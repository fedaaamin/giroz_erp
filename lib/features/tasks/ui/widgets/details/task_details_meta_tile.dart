import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class TaskDetailsMetaTile extends StatelessWidget {
  const TaskDetailsMetaTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.accent = AppColors.secondary,
    this.valueColor,
    this.trailing,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final Color accent;
  final Color? valueColor;
  final Widget? trailing;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canTap = enabled && onTap != null;

    return Material(
      color: isDark ? const Color(0xFF1E2632) : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: canTap ? onTap : null,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 98),
          padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.07)
                  : const Color(0xFFEBEEF5),
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 16, color: accent),
                  ),
                  const Spacer(),
                  if (trailing != null)
                    trailing!
                  else if (canTap)
                    Icon(
                      Icons.edit_outlined,
                      size: 15,
                      color: isDark
                          ? Colors.white30
                          : const Color(0xFFB7BFC9),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? Colors.white54
                      : AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  color: valueColor ??
                      (isDark ? Colors.white : AppColors.onSurface),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
