import 'package:flutter/material.dart';

class TaskFieldLabel extends StatelessWidget {
  const TaskFieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.05,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
