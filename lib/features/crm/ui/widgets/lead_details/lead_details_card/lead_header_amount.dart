import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details_item.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class LeadHeaderAmount extends StatelessWidget {
  const LeadHeaderAmount({
    super.key,
    required this.item,
    required this.targeted,
  });

  final LeadDetailsItem item;
  final String targeted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = NumberFormat('#,##0.00', 'en');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _money(targeted, emphasized: true),
        if (item.amountClosed > 0)
          _money(
            '${l10n.crmAmountClosed}\n'
            ' ${format.format(item.amountClosed)} EGP',
          ),
        if (item.closedLoseAmount > 0)
          _money(
            '${l10n.crmAmountLost} ${format.format(item.closedLoseAmount)}',
          ),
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
