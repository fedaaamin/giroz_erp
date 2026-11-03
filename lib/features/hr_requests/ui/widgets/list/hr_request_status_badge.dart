import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/hr_request.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrRequestStatusBadge extends StatelessWidget {
  const HrRequestStatusBadge({
    super.key,
    required this.status,
    this.statusName,
  });

  final HrRequestStatus status;
  final String? statusName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (bg, fg, border, fallback) = switch (status) {
      HrRequestStatus.pending => (
          AppColors.accentAmber.withValues(alpha: 0.18),
          const Color(0xFF92400E),
          AppColors.accentAmber.withValues(alpha: 0.35),
          l10n.pending,
        ),
      HrRequestStatus.approved => (
          AppColors.accentGreen.withValues(alpha: 0.16),
          const Color(0xFF166534),
          AppColors.accentGreen.withValues(alpha: 0.35),
          l10n.approved,
        ),
      HrRequestStatus.rejected => (
          AppColors.danger.withValues(alpha: 0.14),
          const Color(0xFF93000A),
          AppColors.danger.withValues(alpha: 0.28),
          l10n.rejected,
        ),
    };
    final label = (statusName ?? '').trim().isEmpty ? fallback : statusName!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.15,
          color: fg,
        ),
      ),
    );
  }
}
