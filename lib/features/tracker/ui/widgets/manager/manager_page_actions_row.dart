import 'package:flutter/material.dart';

/// Action strip under hub app bar — right-aligned, HR-style spacing.
class ManagerPageActionsRow extends StatelessWidget {
  const ManagerPageActionsRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: children,
      ),
    );
  }
}
