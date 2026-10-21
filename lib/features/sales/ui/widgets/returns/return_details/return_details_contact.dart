import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/return/sales_return.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_contact_chip.dart';

class ReturnDetailsContact extends StatelessWidget {
  const ReturnDetailsContact({super.key, required this.salesReturn});

  final SalesReturn salesReturn;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];
    final phone = salesReturn.phone?.trim();
    final email = salesReturn.email?.trim();

    if (phone != null && phone.isNotEmpty) {
      chips.add(
        QuotationDetailsContactChip(
          icon: Icons.phone_outlined,
          text: phone,
        ),
      );
    }
    if (email != null && email.isNotEmpty) {
      chips.add(
        QuotationDetailsContactChip(
          icon: Icons.mail_outline,
          text: email,
        ),
      );
    }
    if (chips.isEmpty) return const SizedBox.shrink();

    return Wrap(spacing: 6, runSpacing: 6, children: chips);
  }
}
