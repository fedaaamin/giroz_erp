import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr/ui/widgets/dashboard/hr_date_range_date_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class HrDateRangeFromToFields extends StatelessWidget {
  const HrDateRangeFromToFields({
    super.key,
    required this.fromDate,
    required this.toDate,
    required this.onPickFrom,
    required this.onPickTo,
  });

  final DateTime? fromDate;
  final DateTime? toDate;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        Expanded(
          child: HrDateRangeDateField(
            label: l10n.fromDate,
            value: fromDate,
            onTap: onPickFrom,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: HrDateRangeDateField(
            label: l10n.toDate,
            value: toDate,
            onTap: onPickTo,
          ),
        ),
      ],
    );
  }
}
