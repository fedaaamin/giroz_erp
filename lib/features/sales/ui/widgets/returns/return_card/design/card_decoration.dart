import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/ui/widgets/sales_order/sales_order_card/sales_order_status_style.dart';

BoxDecoration cardDecoration(
    ColorScheme scheme,
    bool isDark,
    SalesOrderStatusStyle status,
    double radius,
    ) {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? [scheme.surfaceContainerHigh, scheme.surface]
          : [Colors.white, const Color(0xFFF7FAFF)],
    ),
    border: Border.all(
      color: status.accent.withValues(alpha: isDark ? 0.35 : 0.18),
    ),
    boxShadow: [
      BoxShadow(
        color: status.accent.withValues(alpha: isDark ? 0.12 : 0.08),
        blurRadius: 18,
        offset: const Offset(0, 8),
      ),
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ],
  );
}