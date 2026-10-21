import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_contact_chip.dart';

class QuotationDetailsCustomerSubtitle extends StatelessWidget {
  const QuotationDetailsCustomerSubtitle({
    super.key,
    required this.quotation,
  });

  final Quotation quotation;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];

    final phone = quotation.customerPhone?.trim();
    if (phone != null && phone.isNotEmpty) {
      chips.add(
        QuotationDetailsContactChip(
          icon: Icons.phone_outlined,
          text: phone,
        ),
      );
    }

    final email = quotation.customerEmail?.trim();
    if (email != null && email.isNotEmpty) {
      chips.add(
        QuotationDetailsContactChip(
          icon: Icons.mail_outline,
          text: email,
        ),
      );
    }

    if (chips.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: chips,
    );
  }
}
