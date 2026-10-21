import 'package:flutter/material.dart';
import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';
import 'package:giroz_erp/features/sales/ui/widgets/quotation/quotation_details/quotation_details_contact_chip.dart';

class CreatedDeliveryContactChips extends StatelessWidget {
  const CreatedDeliveryContactChips({super.key, required this.delivery});

  final Delivery delivery;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];
    final phone = delivery.phone?.trim() ?? '';
    final email = delivery.customerEmail?.trim() ?? '';
    if (phone.isNotEmpty) {
      chips.add(
        QuotationDetailsContactChip(icon: Icons.phone_outlined, text: phone),
      );
    }
    if (email.isNotEmpty) {
      chips.add(
        QuotationDetailsContactChip(icon: Icons.mail_outline, text: email),
      );
    }
    if (chips.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 6, runSpacing: 6, children: chips);
  }
}
