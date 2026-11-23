import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/dashboard/ui/widgets/tasks/task_dashboard_widget_tile.dart';
import 'package:giroz_erp/features/tasks/data/models/task_dashboard_widget_item.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// Priority-focus style section for Recent / Opened / Overdue.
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(widget.icon, color: widget.accent, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.title.toUpperCase(),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  fontSize: 12,
                  color: isDark ? Colors.white70 : AppColors.onSurfaceVariant,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: widget.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                '${widget.items.length}',
                style: TextStyle(
                  color: widget.accent,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (widget.items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                l10n.noTasks,
                style: TextStyle(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.4),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          )
        else ...[
          for (final item in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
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
