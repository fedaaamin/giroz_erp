import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/hr_request_card_vm.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_request_card_body.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_request_card_header.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/request_created_on_line.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/request_soft_card_decoration.dart';

class HrRequestCard extends StatelessWidget {
  const HrRequestCard({
    super.key,
    required this.request,
    this.onReview,
  });

  final HrRequestCardVm request;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final faded = request.status == HrRequestStatus.rejected;
    final accent = switch (request.status) {
      HrRequestStatus.pending => AppColors.accentAmber,
      HrRequestStatus.approved => AppColors.accentGreen,
      HrRequestStatus.rejected => AppColors.danger,
    };

    return Opacity(
      opacity: faded ? 0.88 : 1,
      child: InkWell(
        onTap: onReview,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: requestSoftCardDecoration(
            isDark: isDark,
            scheme: scheme,
            radius: 14,
            borderColor: accent.withValues(alpha: isDark ? 0.28 : 0.18),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HrRequestCardHeader(request: request),
                const SizedBox(height: 8),
                HrRequestCardBody(request: request),
                if (request.requestedOn != null) ...[
                  const SizedBox(height: 6),
                  RequestCreatedOnLine(dateLabel: request.requestedOn!),
                ],
                const SizedBox(height: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
