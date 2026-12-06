import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_widget_tile.dart';
import 'package:giroz_erp/features/tasks/data/models/dashboard/task_dashboard_widget_item.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Ticket-style Recent / Opened / Overdue section.
class TaskDashboardWidgetSection extends StatefulWidget {
  const TaskDashboardWidgetSection({
    super.key,
    required this.title,
    required this.items,
    this.onOpenItem,
    this.accent = AppColors.secondary,
    this.icon = Icons.list_alt_rounded,
    this.previewLimit,
  });

  final String title;
  final List<TaskDashboardWidgetItem> items;
  final ValueChanged<TaskDashboardWidgetItem>? onOpenItem;
  final Color accent;
  final IconData icon;

  /// When set, show this many rows until user taps Show More.
  final int? previewLimit;

  @override
  State<TaskDashboardWidgetSection> createState() =>
      _TaskDashboardWidgetSectionState();
}

class _TaskDashboardWidgetSectionState
    extends State<TaskDashboardWidgetSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final limit = widget.previewLimit;
    final canToggle = limit != null && widget.items.length > limit;
    final visible = canToggle && !_expanded
        ? widget.items.take(limit).toList()
        : widget.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Icon(widget.icon, color: widget.accent, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      letterSpacing: -0.2,
                      color: isDark ? Colors.white : AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 3,
                    width: 36,
                    decoration: BoxDecoration(
                      color: widget.accent,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: widget.accent.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                '${widget.items.length}',
                style: TextStyle(
                  color: widget.accent,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (widget.items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                l10n.noTasks,
                style: TextStyle(
                  color: isDark
                      ? Colors.white38
                      : AppColors.onSurfaceVariant.withValues(alpha: 0.7),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          )
        else ...[
          for (final item in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TaskDashboardWidgetTile(
                item: item,
                onTap: widget.onOpenItem == null
                    ? null
                    : () => widget.onOpenItem!(item),
              ),
            ),
          if (canToggle)
            Align(
              alignment: Alignment.center,
              child: TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                style: TextButton.styleFrom(
                  foregroundColor: widget.accent,
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                child: Text(_expanded ? l10n.showLess : l10n.showMore),
              ),
            ),
        ],
      ],
    );
  }
}
