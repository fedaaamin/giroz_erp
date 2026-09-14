import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_state.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<StageMovePayload?> showCrmCreateQuotationConfirmDialog(
  BuildContext context,
  Lead lead,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.crmCreateQuotationTitle(lead.name)),
        content: Text(l10n.crmCreateQuotationBody),
        actionsOverflowAlignment: OverflowBarAlignment.end,
        actionsOverflowDirection: VerticalDirection.down,
        actionsOverflowButtonSpacing: 8,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.crmCreateQuotation),
          ),
        ],
      );
    },
  );
  if (confirmed != true) return null;

  final estimated = lead.value > 0 ? lead.value : 1.0;
  final quotationNumber = lead.quotationNumber?.trim().isNotEmpty == true
      ? lead.quotationNumber!.trim()
      : 'QTN-${DateTime.now().year}-${lead.id.hashCode.abs() % 900 + 100}';

  return StageMovePayload(
    quotationNumber: quotationNumber,
    estimatedValue: estimated,
    openQuotationForm: true,
  );
}
