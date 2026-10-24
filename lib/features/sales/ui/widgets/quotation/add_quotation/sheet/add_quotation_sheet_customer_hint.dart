import 'package:flutter/material.dart';

class AddQuotationSheetCustomerHint extends StatelessWidget {
  const AddQuotationSheetCustomerHint({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(message, style: TextStyle(color: scheme.onSurfaceVariant)),
    );
  }
}
