import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/manager_display_helpers.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_status_chip.dart';

/// Customer name plus type and status chips of an approval.
class ApprovalCardHeader extends StatelessWidget {
  const ApprovalCardHeader({super.key, required this.approval});

  final ApprovalRequest approval;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            approval.customerName,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ),
        ManagerStatusChip(
          label: approvalTypeLabel(l10n, approval.type),
          tone: ManagerChipTone.info,
        ),
        const SizedBox(width: 6),
        ManagerStatusChip(
          label: approvalStatusLabel(l10n, approval.status),
          tone: approvalStatusTone(approval.status),
        ),
      ],
    );
  }
}
