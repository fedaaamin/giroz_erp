import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/hr_request.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_request_card_meta_pills.dart';

class HrRequestCardBody extends StatelessWidget {
  const HrRequestCardBody({super.key, required this.request});

  final HrRequest request;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surface.withValues(alpha: 0.4)
            : AppColors.secondary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              request.type,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.secondary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            request.italicNote
                ? '"${request.description}"'
                : request.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 1.3,
              fontStyle: request.italicNote
                  ? FontStyle.italic
                  : FontStyle.normal,
              fontWeight: FontWeight.w500,
              color: isDark ? scheme.onSurface : AppColors.onSurface,
            ),
          ),
          if ((request.rejectionReason ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Rejected: ${request.rejectionReason}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.danger.withValues(alpha: 0.95),
              ),
            ),
          ],
          const SizedBox(height: 6),
          HrRequestCardMetaPills(request: request),
        ],
      ),
    );
  }
}
