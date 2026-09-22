import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_employee_action_sheet.dart';
import 'package:giroz_erp/features/hr/presentation/widgets/details/hr_leave_line.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<void> showHrEmployeeLeaveSheet({
  required BuildContext context,
  required bool remaining,
  required int taken,
  required int balance,
}) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => HrEmployeeActionSheet(
      title: remaining ? l10n.remainingBalance : l10n.totalLeaveTaken,
      primaryLabel: l10n.close,
      onPrimary: () => Navigator.pop(ctx),
      showCancel: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            remaining
                ? l10n.daysRemainingAnnual(balance)
                : l10n.daysTakenThisYear(taken),
            style: Theme.of(ctx).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          if (taken == 0 && !remaining) ...[
            HrLeaveLine(label: l10n.annual, value: '0'),
            HrLeaveLine(label: l10n.sick, value: '0'),
            HrLeaveLine(label: l10n.unpaid, value: '0'),
          ] else if (remaining) ...[
            HrLeaveLine(
              label: l10n.annual,
              value: '${(balance * 0.78).round()}',
            ),
            HrLeaveLine(
              label: l10n.sick,
              value: '${(balance * 0.17).round()}',
            ),
            HrLeaveLine(
              label: l10n.unpaid,
              value:
                  '${balance - (balance * 0.78).round() - (balance * 0.17).round()}',
            ),
          ] else ...[
            HrLeaveLine(
              label: l10n.annual,
              value: '${(taken * 0.67).round()}',
            ),
            HrLeaveLine(
              label: l10n.sick,
              value: '${(taken * 0.25).round()}',
            ),
            HrLeaveLine(
              label: l10n.unpaid,
              value:
                  '${taken - (taken * 0.67).round() - (taken * 0.25).round()}',
            ),
          ],
        ],
      ),
    ),
  );
}
