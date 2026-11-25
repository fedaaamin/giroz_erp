import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:intl/intl.dart';

enum TaskTimelineEventKind { created, status, note, attachment, field }

class TaskTimelineEventCard extends StatelessWidget {
  const TaskTimelineEventCard({
    super.key,
    required this.title,
    required this.body,
    required this.at,
    required this.kind,
    required this.filled,
    required this.showLine,
    this.trailing,
  });

  final String title;
  final String body;
  final DateTime at;
  final TaskTimelineEventKind kind;
  final bool filled;
  final bool showLine;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled
                    ? AppColors.secondaryBright
                    : scheme.surfaceContainerHigh,
                border: Border.all(color: scheme.surface, width: 2),
              ),
              child: Icon(
                _iconFor(kind),
                size: 14,
                color: filled ? Colors.white : scheme.onSurfaceVariant,
              ),
            ),
            if (showLine)
              Container(
                width: 2,
                height: 56,
                margin: const EdgeInsets.only(top: 4),
                color: scheme.outlineVariant,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text(
                    DateFormat('dd MMM yyyy • HH:mm').format(at),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 4),
                    trailing!,
                  ],
                ],
              ),
              if (body.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

IconData _iconFor(TaskTimelineEventKind kind) {
  return switch (kind) {
    TaskTimelineEventKind.created => Icons.add_rounded,
    TaskTimelineEventKind.status => Icons.swap_horiz_rounded,
    TaskTimelineEventKind.note => Icons.chat_bubble_outline_rounded,
    TaskTimelineEventKind.attachment => Icons.attach_file_rounded,
    TaskTimelineEventKind.field => Icons.edit_outlined,
  };
}
