import 'package:flutter/material.dart';

class SalesFormLabel extends StatelessWidget {
  const SalesFormLabel(
    this.text, {
    super.key,
    this.letterSpacing = 0.6,
  });

  final String text;
  final double letterSpacing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: letterSpacing,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
