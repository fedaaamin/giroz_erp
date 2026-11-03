import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/team_pending_count.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_req_text.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_request_stat_chip.dart';

class HrRequestsStatsRow extends StatelessWidget {
  const HrRequestsStatsRow({
    super.key,
    required this.pendingCount,
  });

  final TeamPendingCount pendingCount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 102,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          HrRequestStatChip(
            label: hrReqText(context, 'TOTAL PENDING'),
            value: '${pendingCount.totalPendingCount}',
            valueColor: AppColors.danger,
            detail: hrReqText(
              context,
              'All requests waiting for any approval',
            ),
          ),
          const SizedBox(width: 12),
          HrRequestStatChip(
            label: hrReqText(context, 'MANAGER'),
            value: '${pendingCount.pendingManagerApprovalCount}',
            valueColor: AppColors.secondary,
            detail: hrReqText(
              context,
              'Waiting for manager approval',
            ),
          ),
          const SizedBox(width: 12),
          HrRequestStatChip(
            label: hrReqText(context, 'HR'),
            value: pendingCount.pendingHrApprovalCount
                .toString()
                .padLeft(2, '0'),
            valueColor: AppColors.accentGreen,
            detail: hrReqText(
              context,
              'Waiting for HR approval',
            ),
          ),
        ],
      ),
    );
  }
}
