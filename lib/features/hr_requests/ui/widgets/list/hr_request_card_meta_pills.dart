import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/hr_request.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/hr_request_meta_pill.dart';

class HrRequestCardMetaPills extends StatelessWidget {
  const HrRequestCardMetaPills({
    super.key,
    required this.request,
  });

  final HrRequest request;

  @override
  Widget build(BuildContext context) {
    final pills = <(IconData, String, Color)>[];

    if (request.metaLabel != null) {
      final icon = switch (request.metaKind) {
        HrRequestMetaKind.amount => Icons.payments_outlined,
        HrRequestMetaKind.dateRange => Icons.date_range_rounded,
        HrRequestMetaKind.days => Icons.event_available_rounded,
        HrRequestMetaKind.time => Icons.schedule_rounded,
        HrRequestMetaKind.none => Icons.info_outline_rounded,
      };
      pills.add((icon, request.metaLabel!, AppColors.secondary));
    } else if (request.daysRequested != null) {
      pills.add((
        Icons.event_available_rounded,
        '${request.daysRequested} days',
        AppColors.secondary,
      ));
    }

    if ((request.managerName ?? '').isNotEmpty) {
      pills.add((
        Icons.badge_outlined,
        'Manager: ${request.managerName}',
        AppColors.secondaryBright,
      ));
    }
    if ((request.hrName ?? '').isNotEmpty) {
      pills.add((
        Icons.support_agent_rounded,
        'HR: ${request.hrName}',
        AppColors.accentGreen,
      ));
    }
    if (request.hasAttachment) {
      pills.add((
        Icons.attach_file_rounded,
        'Attachment',
        AppColors.accentAmber,
      ));
    }

    if (pills.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final pill in pills)
          HrRequestMetaPill(
            icon: pill.$1,
            label: pill.$2,
            accent: pill.$3,
          ),
      ],
    );
  }
}
