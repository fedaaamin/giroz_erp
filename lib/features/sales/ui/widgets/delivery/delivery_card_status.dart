import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card/sales_order_status_style.dart';

SalesOrderStatusStyle deliveryCardStatusStyle({
  required bool isDark,
  String? severity,
  String? label,
}) {
  return switch (_deliveryStatusKey(severity, label)) {
    'success' => _deliveryStatus(
        isDark: isDark,
        accent: AppColors.accentGreen,
        lightBg: const Color(0xFFECFDF5),
        lightFg: const Color(0xFF047857),
        darkFg: const Color(0xFF6EE7B7),
        icon: Icons.check_circle_rounded,
      ),
    'primary' => _deliveryStatus(
        isDark: isDark,
        accent: AppColors.secondary,
        lightBg: const Color(0xFFEFF6FF),
        lightFg: const Color(0xFF1D4ED8),
        darkFg: const Color(0xFF93C5FD),
        icon: Icons.local_shipping_rounded,
      ),
    'danger' => _deliveryStatus(
        isDark: isDark,
        accent: AppColors.danger,
        lightBg: const Color(0xFFFFDAD6),
        lightFg: AppColors.danger,
        darkFg: const Color(0xFFFCA5A5),
        icon: Icons.cancel_rounded,
      ),
    _ => _deliveryStatus(
        isDark: isDark,
        accent: AppColors.accentAmber,
        lightBg: const Color(0xFFFFFBEB),
        lightFg: const Color(0xFFB45309),
        darkFg: const Color(0xFFFCD34D),
        icon: Icons.schedule_rounded,
      ),
  };
}

String _deliveryStatusKey(String? severity, String? label) {
  final severityText = severity?.trim() ?? '';
  if (severityText.isNotEmpty) return severityText.toLowerCase();
  return (label ?? '').trim().toLowerCase();
}

SalesOrderStatusStyle _deliveryStatus({
  required bool isDark,
  required Color accent,
  required Color lightBg,
  required Color lightFg,
  required Color darkFg,
  required IconData icon,
}) {
  return SalesOrderStatusStyle(
    accent: accent,
    bg: isDark ? accent.withValues(alpha: 0.18) : lightBg,
    fg: isDark ? darkFg : lightFg,
    icon: icon,
  );
}
