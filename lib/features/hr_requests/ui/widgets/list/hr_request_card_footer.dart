import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/hr_request.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_request_circle_icon_btn.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrRequestCardFooter extends StatelessWidget {
  const HrRequestCardFooter({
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
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        if (onMail != null) ...[
          HrRequestCircleIconBtn(
            icon: Icons.mail_outline_rounded,
            onTap: onMail,
          ),
          const SizedBox(width: 8),
        ],
        if (onCall != null) ...[
          HrRequestCircleIconBtn(
            icon: Icons.call_outlined,
            onTap: onCall,
          ),
          const SizedBox(width: 8),
        ],
        if (request.status == HrRequestStatus.rejected && onArchive != null)
          TextButton(
            onPressed: onArchive,
            style: TextButton.styleFrom(
              foregroundColor: scheme.onSurfaceVariant,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.archive,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.archive_outlined, size: 18),
              ],
            ),
          ),
        const Spacer(),
        TextButton(
          onPressed: onReview ?? onViewReceipt,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.secondary,
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.reviewDetails,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 18),
            ],
          ),
        ),
      ],
    );
  }
}
