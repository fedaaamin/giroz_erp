import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';

class SalesOrderStatusStyle {
  const SalesOrderStatusStyle({
    required this.accent,
    required this.bg,
    required this.fg,
    required this.icon,
  });

  final Color accent;
  final Color bg;
  final Color fg;
  final IconData icon;
}

SalesOrderStatusStyle salesOrderStatusStyle(String status, bool isDark) {
  return switch (status.toLowerCase()) {
    'confirmed' => SalesOrderStatusStyle(
        accent: AppColors.accentGreen,
        bg: isDark
            ? AppColors.accentGreen.withValues(alpha: 0.18)
            : const Color(0xFFECFDF5),
        fg: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857),
        icon: Icons.check_circle_rounded,
      ),
    'processing' => SalesOrderStatusStyle(
        accent: AppColors.secondary,
        bg: isDark
            ? AppColors.secondary.withValues(alpha: 0.2)
            : const Color(0xFFEFF6FF),
        fg: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8),
        icon: Icons.sync_rounded,
      ),
    'draft' => SalesOrderStatusStyle(
        accent: const Color(0xFF64748B),
        bg: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : const Color(0xFFF1F5F9),
        fg: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
        icon: Icons.edit_note_rounded,
      ),
    _ => SalesOrderStatusStyle(
        accent: AppColors.accentAmber,
        bg: isDark
            ? AppColors.accentAmber.withValues(alpha: 0.18)
            : const Color(0xFFFFFBEB),
        fg: isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
        icon: Icons.schedule_rounded,
      ),
  };
}

class SalesOrderStatusPill extends StatelessWidget {
  const SalesOrderStatusPill({
    super.key,
    required this.style,
    required this.label,
  });

  final SalesOrderStatusStyle style;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 14, color: style.fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: style.fg,
            ),
          ),
        ],
      ),
    );
  }
}
