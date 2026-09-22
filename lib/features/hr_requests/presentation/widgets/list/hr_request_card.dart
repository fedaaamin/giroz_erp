import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_entity_l10n.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/hr_request.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/list/hr_request_avatar.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/list/hr_request_card_footer.dart';
import 'package:giroz_erp/features/hr_requests/presentation/widgets/list/hr_request_status_badge.dart';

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

    return Opacity(
      opacity: faded ? 0.85 : 1,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? scheme.surfaceContainerHigh : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? scheme.outlineVariant.withValues(alpha: 0.4)
                : const Color(0xFFE2E8F0),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HrRequestAvatar(name: request.employeeName, initials: request.initials),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.employeeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isDark ? scheme.onSurface : AppColors.onSurface,
                        ),
                      ),
                      Text(
                        request.department,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Align(
                    alignment: Alignment.topRight,
                    child: HrRequestStatusBadge(status: request.status),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? scheme.surface.withValues(alpha: 0.35)
                    : const Color(0xFFF8F9FF).withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.55),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          request.type.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.05,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          request.code,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'monospace',
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    request.italicNote
                        ? '"${request.description}"'
                        : request.description,
                    style: TextStyle(
                      fontSize: 14,
                      fontStyle:
                          request.italicNote ? FontStyle.italic : FontStyle.normal,
                      color: isDark ? scheme.onSurface : AppColors.onSurface,
                      height: 1.35,
                    ),
                  ),
                  if (request.metaLabel != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          switch (request.metaKind) {
                            HrRequestMetaKind.amount => Icons.payments_outlined,
                            HrRequestMetaKind.dateRange =>
                              Icons.calendar_today_rounded,
                            HrRequestMetaKind.none => Icons.info_outline_rounded,
                          },
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          request.metaLabel!,
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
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
    );
  }
}

