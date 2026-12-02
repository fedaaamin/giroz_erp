import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/approval_action_buttons.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/approval_card_header.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/approval_suggested_tasks.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';

/// One approval request with approve / reject buttons while pending.
class ApprovalCard extends StatelessWidget {
  const ApprovalCard({
    super.key,
    required this.approval,
    required this.deciding,
    required this.onApprove,
    required this.onReject,
  });

  final ApprovalRequest approval;

  /// True while this request is being sent to the server.
  final bool deciding;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final suggestedTasks = _suggestedTasks();
    return ManagerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ApprovalCardHeader(approval: approval),
          Text(
            approval.salesmanName,
            style: TextStyle(color: TrackerColors.textMuted),
          ),
          const SizedBox(height: 6),
          Text(approval.summary),
          if (suggestedTasks.isNotEmpty)
            ApprovalSuggestedTasks(tasks: suggestedTasks),
          if (approval.amount > 0)
            Text(
              Money.format(approval.amount),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
          if (approval.status == ApprovalStatus.pending) ...[
            const SizedBox(height: 10),
            ApprovalActionButtons(
              deciding: deciding,
              onApprove: onApprove,
              onReject: onReject,
            ),
          ],
        ],
      ),
    );
  }

  List<TaskChecklistItem> _suggestedTasks() {
    if (approval.type != ApprovalType.newCustomer) return const [];
    return TaskChecklistItem.decodeList(
      approval.payload['suggestedTasks'] ?? '',
    );
  }
}
