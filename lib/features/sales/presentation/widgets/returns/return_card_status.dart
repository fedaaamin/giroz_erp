import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/sales/presentation/widgets/common/sales_document_status_style.dart';

SalesDocumentStatusStyle returnCardStatusStyle(String status, bool isDark) {
  return switch (status.toLowerCase()) {
    'approved' || 'completed' => SalesDocumentStatusStyle(
        bg: isDark
            ? AppColors.accentGreen.withValues(alpha: 0.2)
            : const Color(0xFFE6F4EA),
        fg: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF1E7E34),
        border: AppColors.accentGreen.withValues(alpha: 0.25),
      ),
    'rejected' => SalesDocumentStatusStyle(
        bg: isDark
            ? AppColors.danger.withValues(alpha: 0.18)
            : const Color(0xFFFFDAD6).withValues(alpha: 0.4),
        fg: isDark ? const Color(0xFFFCA5A5) : AppColors.danger,
        border: AppColors.danger.withValues(alpha: 0.25),
      ),
    _ => SalesDocumentStatusStyle(
        bg: isDark
            ? AppColors.accentAmber.withValues(alpha: 0.2)
            : const Color(0xFFFFFBEB),
        fg: isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
        border: AppColors.accentAmber.withValues(alpha: 0.3),
      ),
  };
}
