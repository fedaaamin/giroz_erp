import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_document_status_style.dart';

SalesDocumentStatusStyle quotationCardStatusStyle({
  required bool isDark,
  String? severity,
  String? label,
}) {
  final key = _firstNonEmpty(severity, label).toLowerCase();
  return switch (key) {
    'primary' || 'confirmed' || 'sent' => SalesDocumentStatusStyle(
        bg: isDark
            ? AppColors.secondary.withValues(alpha: 0.2)
            : const Color(0xFFD3E3FD).withValues(alpha: 0.35),
        fg: isDark ? const Color(0xFF93C5FD) : const Color(0xFF005A9C),
        border: AppColors.secondary.withValues(alpha: 0.25),
      ),
    'success' => SalesDocumentStatusStyle(
        bg: isDark
            ? AppColors.accentGreen.withValues(alpha: 0.18)
            : AppColors.accentGreen.withValues(alpha: 0.12),
        fg: isDark ? const Color(0xFF86EFAC) : AppColors.accentGreen,
        border: AppColors.accentGreen.withValues(alpha: 0.25),
      ),
    'warning' => SalesDocumentStatusStyle(
        bg: isDark
            ? AppColors.accentAmber.withValues(alpha: 0.18)
            : AppColors.accentAmber.withValues(alpha: 0.12),
        fg: isDark ? const Color(0xFFFCD34D) : AppColors.accentAmber,
        border: AppColors.accentAmber.withValues(alpha: 0.25),
      ),
    'danger' || 'expired' => SalesDocumentStatusStyle(
        bg: isDark
            ? AppColors.danger.withValues(alpha: 0.18)
            : const Color(0xFFFFDAD6).withValues(alpha: 0.4),
        fg: isDark ? const Color(0xFFFCA5A5) : AppColors.danger,
        border: AppColors.danger.withValues(alpha: 0.25),
      ),
    _ => SalesDocumentStatusStyle(
        bg: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : const Color(0xFFE3E2E9),
        fg: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF44474E),
        border: const Color(0xFFC4C6D0).withValues(alpha: 0.4),
      ),
  };
}

String _firstNonEmpty(String? a, String? b) {
  if (a != null && a.trim().isNotEmpty) return a;
  if (b != null && b.trim().isNotEmpty) return b;
  return '';
}
