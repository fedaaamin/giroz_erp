import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/team_pending_count.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_request_stat_chip.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrRequestsStatsRow extends StatelessWidget {
  const HrRequestsStatsRow({super.key, required this.pendingCount});

  final TeamPendingCount pendingCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SizedBox(
      height: 102,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          HrRequestStatChip(
            label: l10n.totalPending,
            value: '${pendingCount.totalPendingCount}',
            valueColor: AppColors.danger,
            detail: l10n.totalPendingDetail,
          ),
          const SizedBox(width: 12),
          HrRequestStatChip(
            label: l10n.manager,
            value: '${pendingCount.pendingManagerApprovalCount}',
            valueColor: AppColors.secondary,
            detail: l10n.waitingManagerApproval,
          ),
          const SizedBox(width: 12),
          HrRequestStatChip(
            label: l10n.hr,
            value: pendingCount.pendingHrApprovalCount.toString().padLeft(
              2,
              '0',
            ),
            valueColor: AppColors.accentGreen,
            detail: l10n.waitingHrApproval,
          ),
        ],
      ),
    );
  }
}
