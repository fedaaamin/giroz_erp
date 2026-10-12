import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/search_fields_style/crm_search_field_style.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/search_fields_style/date_field.dart';
import 'package:giroz_erp/features/crm/ui/widgets/search/search_fields_style/label_field.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class CrmAdvancedSearchDateFields extends StatelessWidget {
  const CrmAdvancedSearchDateFields({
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
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat.yMMMd();
    InputDecoration fieldDeco(String hint) =>
        crmSearchFieldStyle(hint: hint, scheme: scheme, isDark: isDark);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CrmAdvancedSearchFieldLabel(l10n.crmFromDate),
              CrmAdvancedSearchDateField(
                value: fromDate == null ? null : dateFmt.format(fromDate!),
                hint: l10n.crmFromDateHint,
                fieldDeco: fieldDeco,
                onTap: onPickFrom,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CrmAdvancedSearchFieldLabel(l10n.crmToDate),
              CrmAdvancedSearchDateField(
                value: toDate == null ? null : dateFmt.format(toDate!),
                hint: l10n.crmToDateHint,
                fieldDeco: fieldDeco,
                onTap: onPickTo,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
