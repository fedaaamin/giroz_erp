import 'package:flutter/material.dart';

class TaskTabSectionHeader extends StatelessWidget {
  const TaskTabSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.actionIcon = Icons.add_rounded,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
        if (onAction != null)
          actionLabel == null
              ? IconButton(
                  onPressed: onAction,
                  tooltip: title,
                  icon: Icon(actionIcon, size: 22),
                )
              : TextButton.icon(
                  onPressed: onAction,
                  icon: Icon(actionIcon, size: 18),
                  label: Text(actionLabel!),
                ),
      ],
    );
  }
}
