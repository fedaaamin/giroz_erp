import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/data/models/hr_request_card_vm.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/request_status_colors.dart';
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
    final fallback = switch (status) {
      HrRequestStatus.pending => l10n.pending,
      HrRequestStatus.approved => l10n.approved,
      HrRequestStatus.rejected => l10n.rejected,
    };
    final label = (statusName ?? '').trim().isEmpty ? fallback : statusName!;
    final colors = RequestStatusColors.fromHrStatus(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(99),
        border: colors.border == null
            ? null
            : Border.all(color: colors.border!),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.15,
          color: colors.foreground,
        ),
      ),
    );
  }
}
