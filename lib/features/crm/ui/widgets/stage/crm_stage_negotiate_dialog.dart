import 'package:flutter/material.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

Future<bool?> showCrmMoveToNegotiateDialog(
  BuildContext context,
  LeadCard card,
) {
  final l10n = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.crmMoveToNegotiateTitle),
        content: Text(l10n.crmMoveToNegotiateBody(card.title)),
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
            child: Text(l10n.crmConfirmProceed),
          ),
        ],
      );
    },
  );
}
