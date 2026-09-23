import 'package:flutter/material.dart';


class HrLeaveLine extends StatelessWidget {
  const HrLeaveLine({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text('$value days', style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
