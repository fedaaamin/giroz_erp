import 'package:giroz_erp/features/tracker/logic/cubit/tracker_tasks_cubit.dart';
import 'package:giroz_erp/features/tracker/ui/helpers/tracker_task_kind_matcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/navigation/tracker_navigator.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/customer_360_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/replacement_page.dart';
import 'package:giroz_erp/features/tracker/ui/screens/employee_view/returns_page.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_chip_tone.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_status_chip.dart';

class SupervisorTaskTile extends StatelessWidget {
  const SupervisorTaskTile({
    super.key,
    required this.task,
    required this.customer,
    required this.l10n,
    required this.isAr,
  });

  final AssignedTask task;
  final Customer? customer;
  final TrackerL10n l10n;
  final bool isAr;

  void _open(BuildContext context) {
    final hasReplacement = task.checklist.any(
      (c) => TrackerTaskKindMatcher.isReplacementTask(id: c.id, title: c.title),
    );
    final hasReturn = task.checklist.any(
      (c) => TrackerTaskKindMatcher.isReturnTask(id: c.id, title: c.title),
    );
    if (hasReplacement && !hasReturn) {
      TrackerNavigator.push(context, const ReplacementPage());
      return;
    }
    if (hasReturn && !hasReplacement) {
      TrackerNavigator.push(context, const ReturnsPage());
      return;
    }
    if (customer != null) {
      TrackerNavigator.push(context, Customer360Page(customerId: customer!.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final prioTone = switch (task.priority) {
      TaskPriority.high => TrackerChipTone.danger,
      TaskPriority.medium => TrackerChipTone.warning,
      TaskPriority.low => TrackerChipTone.info,
    };
    final prioLabel = switch (task.priority) {
      TaskPriority.high => l10n.priorityHigh,
      TaskPriority.medium => l10n.priorityMedium,
      TaskPriority.low => l10n.priorityLow,
    };
    final hasReplacement = task.checklist.any(
      (c) => TrackerTaskKindMatcher.isReplacementTask(id: c.id, title: c.title),
    );
    final hasReturn = task.checklist.any(
      (c) => TrackerTaskKindMatcher.isReturnTask(id: c.id, title: c.title),
    );
    return TrackerCard(
      onTap: (customer == null && !hasReplacement && !hasReturn)
          ? null
          : () => _open(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: TrackerColors.primary,
                child: Icon(
                  hasReplacement || hasReturn
                      ? Icons.swap_horiz
                      : Icons.assignment_turned_in,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.taskStop,
                      style: TextStyle(
                        fontSize: 11,
                        color: TrackerColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: TrackerColors.text,
                      ),
                    ),
                    Text(
                      customer?.label(isAr) ?? task.customerName ?? '—',
                      style: TextStyle(
                        color: TrackerColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              TrackerStatusChip(label: prioLabel, tone: prioTone),
            ],
          ),
          if (hasReplacement || hasReturn) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (hasReplacement)
                  GestureDetector(
                    onTap: () =>
                        TrackerNavigator.push(context, const ReplacementPage()),
                    child: TrackerStatusChip(
                      label: l10n.replacementItems,
                      tone: TrackerChipTone.warning,
                    ),
                  ),
                if (hasReturn)
                  GestureDetector(
                    onTap: () =>
                        TrackerNavigator.push(context, const ReturnsPage()),
                    child: TrackerStatusChip(
                      label: l10n.returnItems,
                      tone: TrackerChipTone.info,
                    ),
                  ),
              ],
            ),
          ],
          if (task.checklist.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              task.checklist.map((c) => c.title).join(' · '),
              style: TextStyle(fontSize: 12, color: TrackerColors.textMuted),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              if (task.dueAt != null) ...[
                Icon(Icons.event, size: 14, color: TrackerColors.textMuted),
                const SizedBox(width: 4),
                Text(
                  AppFormat.dateTime(task.dueAt!),
                  style: TextStyle(
                    fontSize: 11,
                    color: TrackerColors.textMuted,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              if (task.areaName != null) ...[
                Icon(
                  Icons.map_outlined,
                  size: 14,
                  color: TrackerColors.textMuted,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    task.areaName!,
                    style: TextStyle(
                      fontSize: 11,
                      color: TrackerColors.textMuted,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              TextButton(
                onPressed: () =>
                    context.read<TrackerTasksCubit>().completeTask(task.id),
                child: Text(l10n.done),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
