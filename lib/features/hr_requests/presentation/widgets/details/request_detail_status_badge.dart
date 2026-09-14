import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/hr_request.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class RequestDetailStatusBadge extends StatelessWidget {
  const RequestDetailStatusBadge({super.key, required this.status});

  final HrRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (bg, fg, label) = switch (status) {
      HrRequestStatus.pending => (
          const Color(0xFFFEF3C7),
          const Color(0xFF92400E),
          l10n.pending,
        ),
      HrRequestStatus.approved => (
          const Color(0xFFDCFCE7),
          const Color(0xFF166534),
          l10n.approved,
        ),
      HrRequestStatus.rejected => (
          const Color(0xFFFFDAD6),
          const Color(0xFF93000A),
          l10n.rejected,
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
