import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<bool?> showCrmCreateSalesOrderConfirmDialog(
  BuildContext context,
  LeadCard card,
) {
  final l10n = AppLocalizations.of(context);
  final customerName = card.displayCustomerName;
  return showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.crmCreateSalesOrderTitle),
        content: Text(l10n.crmCreateSalesOrderBody(customerName)),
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
            child: Text(l10n.crmCreateAndConfirm),
          ),
        ],
      );
    },
  );
}
