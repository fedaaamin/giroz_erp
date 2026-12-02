import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_approvals_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_approvals_state.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/approval_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/approval_reason_dialog.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_empty_state.dart';

/// Approval cards for the loaded inbox. Needs [TrackerApprovalsCubit] above it.
class ApprovalsList extends StatelessWidget {
  const ApprovalsList({super.key, required this.state});

  final TrackerApprovalsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    if (state.inbox.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.45,
            child: ManagerEmptyState(
              icon: Icons.inbox_outlined,
              title: l10n.noApprovals,
            ),
          ),
        ],
      );
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: state.inbox.length,
      itemBuilder: (context, index) {
        final approval = state.inbox[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ApprovalCard(
            approval: approval,
            deciding: state.decidingId == approval.id,
            onApprove: () => context.read<TrackerApprovalsCubit>().decide(
              id: approval.id,
              approve: true,
            ),
            onReject: () => _reject(context, approval.id),
          ),
        );
      },
    );
  }

  Future<void> _reject(BuildContext context, String approvalId) async {
    final l10n = TrackerL10n.of(context);
    final reason = await ApprovalReasonDialog.show(
      context,
      title: l10n.rejectReason,
    );
    if (reason == null || !context.mounted) return;
    await context.read<TrackerApprovalsCubit>().decide(
      id: approvalId,
      approve: false,
      reason: reason,
    );
  }
}
