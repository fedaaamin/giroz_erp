import 'package:flutter/material.dart';

class MyRequestsListEmptyHint extends StatelessWidget {
  const MyRequestsListEmptyHint({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
