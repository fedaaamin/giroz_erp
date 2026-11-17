import 'package:flutter/material.dart';
import 'package:giroz_erp/core/l10n/mock_l10n.dart';
import 'package:giroz_erp/features/hr/data/models/dashboard/hr_dashboard_overview.dart';
import 'package:giroz_erp/features/hr/ui/widgets/manager_view/dashboard/hr_leave_status_chip.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrLeaveRequestsPreview extends StatelessWidget {
  const HrLeaveRequestsPreview({super.key, this.items = const []});

  final List<HrRecentLeaveRequest> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          l10n.hrDashboardNoLeaveRequests,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }

    return Column(
      children: [
        for (final item in items.take(5))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.employeeName,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Text(
                  item.leaveType.mock(context),
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
                HrLeaveStatusChip(
                  status: item.status,
                  statusCode: item.statusCode,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
