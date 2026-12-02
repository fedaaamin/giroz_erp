import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_approvals_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_approvals_state.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/approvals_inbox_content.dart';

/// Pending and decided approval requests from the team.
class ApprovalsInboxPage extends StatelessWidget {
  const ApprovalsInboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return BlocProvider(
      create: (_) => sl<TrackerApprovalsCubit>()..loadInbox(),
      child: BlocConsumer<TrackerApprovalsCubit, TrackerApprovalsState>(
        listenWhen: (previous, current) =>
            current.errorMessage != null &&
            current.errorMessage != previous.errorMessage &&
            current.inbox.isNotEmpty,
        listener: (context, state) =>
            context.showError(state.errorMessage ?? '', isAr: l10n.isAr),
        builder: (context, state) {
          Future<void> reload() async {
            await context.read<TrackerApprovalsCubit>().loadInbox();
          }

          return AppPullRefresh(
            refreshing: state.isLoading,
            onRefresh: reload,
            child: ApprovalsInboxContent(
              state: state,
              onReload: () => reload(),
            ),
          );
        },
      ),
    );
  }
}
