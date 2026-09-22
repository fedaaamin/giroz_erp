import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/hr_request.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrRequestStatusBadge extends StatelessWidget {
  const HrRequestStatusBadge({super.key, required this.status});

  final HrRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (bg, fg, border, label) = switch (status) {
      HrRequestStatus.pending => (
          const Color(0xFFFEF3C7),
          const Color(0xFF92400E),
          const Color(0xFFF59E0B).withValues(alpha: 0.2),
          l10n.pending,
        ),
      HrRequestStatus.approved => (
          const Color(0xFFDCFCE7),
          const Color(0xFF166534),
          const Color(0xFF22C55E).withValues(alpha: 0.2),
          l10n.approved,
        ),
      HrRequestStatus.rejected => (
          const Color(0xFFFFDAD6),
          const Color(0xFF93000A),
          AppColors.danger.withValues(alpha: 0.2),
          l10n.rejected,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.05,
          color: fg,
        ),
      ),
    );
  }
}
