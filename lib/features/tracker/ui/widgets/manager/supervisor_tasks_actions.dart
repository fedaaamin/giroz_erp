import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/manager_navigation.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// Floating buttons: build itinerary and add task. Disabled without reps.
class SupervisorTasksActions extends StatelessWidget {
  const SupervisorTasksActions({
    super.key,
    required this.hasReps,
    required this.onChanged,
  });

  final bool hasReps;

  /// Called after a child screen closes, so the list can reload.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        FloatingActionButton.extended(
          heroTag: 'supervisor-itinerary',
          onPressed: hasReps ? () => _buildItinerary(context) : null,
          icon: const Icon(Icons.route),
          label: Text(l10n.buildItinerary),
        ),
        const SizedBox(height: 10),
        FloatingActionButton.extended(
          heroTag: 'supervisor-task',
          onPressed: hasReps ? () => _addTask(context) : null,
          icon: const Icon(Icons.add_task),
          label: Text(l10n.addTask),
        ),
      ],
    );
  }

  Future<void> _buildItinerary(BuildContext context) async {
    await openBuildItinerary(context);
    onChanged();
  }

  Future<void> _addTask(BuildContext context) async {
    await openAssignTask(context);
    onChanged();
  }
}
