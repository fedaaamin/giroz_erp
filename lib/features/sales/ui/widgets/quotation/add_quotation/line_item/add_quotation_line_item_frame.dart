import 'package:flutter/material.dart';

class AddQuotationLineItemFrame extends StatelessWidget {
  const AddQuotationLineItemFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: SingleChildScrollView(child: child),
        ),
      ),
    );
  }
}
