import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/hr_request.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_request_avatar.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_request_status_badge.dart';

class HrRequestCardHeader extends StatelessWidget {
  const HrRequestCardHeader({super.key, required this.request});

  final HrRequest request;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HrRequestAvatar(name: request.employeeName, initials: request.initials),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                request.employeeName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: isDark ? scheme.onSurface : AppColors.onSurface,
                ),
              ),
              Text(
                request.code,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        HrRequestStatusBadge(
          status: request.status,
          statusName: request.statusName,
        ),
      ],
    );
  }
}
