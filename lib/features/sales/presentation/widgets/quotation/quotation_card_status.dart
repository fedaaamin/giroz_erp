import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_document_status_style.dart';

SalesDocumentStatusStyle quotationCardStatusStyle(String status, bool isDark) {
  return switch (status.toLowerCase()) {
    'sent' => SalesDocumentStatusStyle(
        bg: isDark
            ? AppColors.secondary.withValues(alpha: 0.2)
            : const Color(0xFFD3E3FD).withValues(alpha: 0.35),
        fg: isDark ? const Color(0xFF93C5FD) : const Color(0xFF005A9C),
        border: AppColors.secondary.withValues(alpha: 0.25),
      ),
    'expired' => SalesDocumentStatusStyle(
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
