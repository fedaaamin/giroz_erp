import 'package:flutter/material.dart';

class SalesSheetHandle extends StatelessWidget {
  const SalesSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 48,
        height: 5,
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .outlineVariant
              .withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}
