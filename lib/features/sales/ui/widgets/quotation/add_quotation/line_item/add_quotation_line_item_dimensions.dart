import 'package:flutter/material.dart';

class AddQuotationLineItemDimensions extends StatelessWidget {
  const AddQuotationLineItemDimensions({super.key, required this.dimensions});

  final String dimensions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        dimensions,
        style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
      ),
    );
  }
}
