import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class LeadHeaderAmount extends StatelessWidget {
  const LeadHeaderAmount({
    super.key,
    required this.lead,
    required this.targeted,
  });

  final Lead lead;
  final String targeted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = NumberFormat('#,##0.00', 'en');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _money(targeted, emphasized: true),
        if (lead.amountClosed > 0)
          _money('${l10n.crmAmountClosed}\n'
              ' ${format.format(lead.amountClosed)} EGP'),
        if (lead.closedLoseAmount > 0)
          _money('${l10n.crmAmountLost} ${format.format(lead.closedLoseAmount)}'),
      ],
    );
  }
}

Widget _money(String text, {bool emphasized = false}) {
  return Text(
    emphasized ? '$text EGP' : text,

    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      color: emphasized ? AppColors.secondary : null,
      fontWeight: FontWeight.w800,
      fontSize: emphasized ? 16 : 12,
    ),
  );
}
