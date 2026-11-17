import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/hr_request_card_vm.dart';

/// Shared status → color mapping for team badge + my chip.
class RequestStatusColors {
  const RequestStatusColors({
    required this.background,
    required this.foreground,
    this.border,
  });

  final Color background;
  final Color foreground;
  final Color? border;

  static RequestStatusColors fromLabel(String label) {
    final lower = label.toLowerCase();
    if (lower.contains('approv')) {
      return const RequestStatusColors(
        background: Color(0xFFDCFCE7),
        foreground: Color(0xFF166534),
        border: Color(0xFF86EFAC),
      );
    }
    if (lower.contains('reject') ||
        lower.contains('denied') ||
        lower.contains('cancel')) {
      return const RequestStatusColors(
        background: Color(0xFFFFDAD6),
        foreground: Color(0xFF93000A),
        border: Color(0xFFFECACA),
      );
    }
    if (lower.contains('pend') || lower.contains('wait')) {
      return const RequestStatusColors(
        background: Color(0xFFFFE8D1),
        foreground: Color(0xFF9A3412),
        border: Color(0xFFFCD34D),
      );
    }
    return const RequestStatusColors(
      background: Color(0xFFE8F0FE),
      foreground: AppColors.secondary,
    );
  }

  static RequestStatusColors fromHrStatus(HrRequestStatus status) {
    return switch (status) {
      HrRequestStatus.pending => RequestStatusColors(
          background: AppColors.accentAmber.withValues(alpha: 0.18),
          foreground: const Color(0xFF92400E),
          border: AppColors.accentAmber.withValues(alpha: 0.35),
        ),
      HrRequestStatus.approved => RequestStatusColors(
          background: AppColors.accentGreen.withValues(alpha: 0.16),
          foreground: const Color(0xFF166534),
          border: AppColors.accentGreen.withValues(alpha: 0.35),
        ),
      HrRequestStatus.rejected => RequestStatusColors(
          background: AppColors.danger.withValues(alpha: 0.14),
          foreground: const Color(0xFF93000A),
          border: AppColors.danger.withValues(alpha: 0.28),
        ),
    };
  }
}
