import 'package:flutter/material.dart';

class AddQuotationLineItemTitle extends StatelessWidget {
  const AddQuotationLineItemTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
    );
  }
}
