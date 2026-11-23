import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/claims/hr_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/request_category.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/team_requests_cubit.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_approve_sheet.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_reject_sheet.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class RequestDetailsReviewActions extends StatelessWidget {
  const RequestDetailsReviewActions({super.key, required this.request});

  final EmployeeRequest request;

  @override
  Widget build(BuildContext context) {
    final id = request.id;
    if (id == null) {
      return const SizedBox.shrink();
    }

    final claims = context.watch<ClaimsCubit>().state;
    final teamState = context.watch<TeamRequestsCubit>().state;
    final leaveTypeIds = leaveTypeIdsFrom(teamState.requestTypes);
    final isLeave = isLeaveRequest(request, leaveTypeIds);
    final canApprove = HrClaimAccess.canApproveThisRequest(
      claims,
      isLeave: isLeave,
    );
    final canReject = HrClaimAccess.canRejectThisRequest(
      claims,
      isLeave: isLeave,
    );

    if (!canApprove && !canReject) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final actionLoading = teamState.actionLoading;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(
          children: [
            if (canReject)
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: actionLoading
                        ? null
                        : () => _onReject(context, id),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.danger,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.danger.withValues(
                        alpha: 0.4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: actionLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(l10n.rejectRequest),
                  ),
                ),
              ),
            if (canReject && canApprove) const SizedBox(width: 10),
            if (canApprove)
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: actionLoading
                        ? null
                        : () => _onApprove(context, id),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accentGreen,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.accentGreen.withValues(
                        alpha: 0.4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: actionLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(l10n.approveRequest),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _onApprove(BuildContext context, int id) async {
    final result = await showRequestApproveSheet(context);
    if (result == null || !context.mounted) return;

    final cubit = context.read<TeamRequestsCubit>();
    final l10n = AppLocalizations.of(context);
    final ok = await cubit.approveRequest(id, notes: result.notes);
    if (!context.mounted) return;

    if (ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.requestApproved)));
      Navigator.of(context).pop();
      return;
    }

    final message = cubit.state.errorMessage;
    if (message != null && message.isNotEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _onReject(BuildContext context, int id) async {
    final cubit = context.read<TeamRequestsCubit>();
    final result = await showRequestRejectSheet(
      context: context,
      loadReasons: cubit.fetchRejectReasons,
    );
    if (result == null || !context.mounted) return;

    final l10n = AppLocalizations.of(context);
    final ok = await cubit.rejectRequest(
      id,
      rejectReasonId: result.rejectReasonId,
      rejectReasonNotes: result.rejectReasonNotes,
    );
    if (!context.mounted) return;

    if (ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.requestRejected)));
      Navigator.of(context).pop();
      return;
    }

    final message = cubit.state.errorMessage;
    if (message != null && message.isNotEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
