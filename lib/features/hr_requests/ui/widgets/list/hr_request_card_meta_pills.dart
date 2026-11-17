import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/models/hr_request_card_vm.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/list/shared/request_meta_pill.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class HrRequestCardMetaPills extends StatelessWidget {
  const HrRequestCardMetaPills({super.key, required this.request});

  final HrRequestCardVm request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateFmt = DateFormat('d MMM yyyy');
    final pills = <(IconData, String, Color)>[];

    if (request.metaKind == HrRequestMetaKind.amount &&
        request.metaLabel != null) {
      pills.add((
        Icons.payments_outlined,
        request.metaLabel!,
        AppColors.secondary,
      ));
    }

    if (request.startDate != null) {
      pills.add((
        Icons.event_available_rounded,
        '${l10n.startDate}: ${dateFmt.format(request.startDate!)}',
        AppColors.secondary,
      ));
    }
    if (request.endDate != null) {
      pills.add((
        Icons.event_rounded,
        '${l10n.endDate}: ${dateFmt.format(request.endDate!)}',
        AppColors.secondary,
      ));
    }

    if (request.daysRequested != null) {
      pills.add((
        Icons.schedule_rounded,
        l10n.daysRequestedCount(request.daysRequested!),
        AppColors.secondary,
      ));
    }

    if ((request.managerName ?? '').isNotEmpty) {
      pills.add((
        Icons.badge_outlined,
        '${l10n.manager}: ${request.managerName}',
        AppColors.secondaryBright,
      ));
    }
    if ((request.hrName ?? '').isNotEmpty) {
      pills.add((
        Icons.support_agent_rounded,
        '${l10n.hr}: ${request.hrName}',
        AppColors.accentGreen,
      ));
    }
    if (request.hasAttachment) {
      pills.add((
        Icons.attach_file_rounded,
        l10n.attachments,
        AppColors.accentAmber,
      ));
    }

    if (pills.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final pill in pills)
          RequestMetaPill(icon: pill.$1, label: pill.$2, accent: pill.$3),
      ],
    );
  }
}
