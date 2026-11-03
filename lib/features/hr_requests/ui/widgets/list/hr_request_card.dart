import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/hr_request.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_request_card_body.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_request_card_footer.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_request_card_header.dart';
import 'package:giroz_erp/features/hr/ui/widgets/hr_ui.dart';

class HrRequestCard extends StatelessWidget {
  const HrRequestCard({
    super.key,
    required this.request,
    this.onReview,
    this.onViewReceipt,
    this.onArchive,
    this.onMail,
    this.onCall,
  });

  final HrRequest request;
  final VoidCallback? onReview;
  final VoidCallback? onViewReceipt;
  final VoidCallback? onArchive;
  final VoidCallback? onMail;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final request = this.request.localized(context);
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onReview,
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            decoration: BoxDecoration(
              color: isDark ? scheme.surfaceContainerHigh : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: accent.withValues(alpha: isDark ? 0.28 : 0.18),
              ),
              boxShadow: HrUi.softShadow,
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
                    Text(
                      request.requestedOn!,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 2),
                  HrRequestCardFooter(
                    request: request,
                    onReview: onReview,
                    onViewReceipt: onViewReceipt,
                    onArchive: onArchive,
                    onMail: onMail,
                    onCall: onCall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
