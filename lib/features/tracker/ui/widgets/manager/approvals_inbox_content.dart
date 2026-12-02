import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_approvals_state.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/approvals_list.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_error_view.dart';

/// Loading, error or loaded view of the approvals inbox screen.
class ApprovalsInboxContent extends StatelessWidget {
  const ApprovalsInboxContent({
    super.key,
    required this.state,
    required this.onReload,
  });

  final TrackerApprovalsState state;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    if (state.status == TrackerLoadStatus.failure && state.inbox.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.5,
            child: ManagerErrorView(
              message: state.errorMessage ?? '',
              onRetry: onReload,
            ),
          ),
        ],
      );
    }
    if (state.isLoading && state.inbox.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 240, child: Center(child: CircularProgressIndicator())),
        ],
      );
    }
    return ApprovalsList(state: state);
  }
}
