import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/self_assign_mode_chip.dart';

enum SelfAssignMode { task, visit }

/// Task vs visit toggle for salesman self-assign.
class SelfAssignModeChips extends StatelessWidget {
  const SelfAssignModeChips({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final SelfAssignMode mode;
  final ValueChanged<SelfAssignMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Row(
      children: [
        Expanded(
          child: SelfAssignModeChip(
            selected: mode == SelfAssignMode.task,
            label: l10n.selfAssignAsTask,
            onTap: () => onChanged(SelfAssignMode.task),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SelfAssignModeChip(
            selected: mode == SelfAssignMode.visit,
            label: l10n.selfAssignAsVisit,
            onTap: () => onChanged(SelfAssignMode.visit),
          ),
        ),
      ],
    );
  }
}
