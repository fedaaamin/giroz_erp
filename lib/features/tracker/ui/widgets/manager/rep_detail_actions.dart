import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/manager_navigation.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// Floating buttons on rep detail: build/edit itinerary and add task.
class RepDetailActions extends StatelessWidget {
  const RepDetailActions({
    super.key,
    required this.userId,
    required this.hasItinerary,
    required this.onChanged,
  });

  final String userId;
  final bool hasItinerary;

  /// Called after a child screen closes, so data can reload.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        FloatingActionButton.extended(
          heroTag: 'itinerary-$userId',
          onPressed: () => _buildItinerary(context),
          icon: const Icon(Icons.route),
          label: Text(hasItinerary ? l10n.editItinerary : l10n.buildItinerary),
        ),
        const SizedBox(height: 10),
        FloatingActionButton.extended(
          heroTag: 'task-$userId',
          onPressed: () => _addTask(context),
          icon: const Icon(Icons.add_task),
          label: Text(l10n.addTask),
        ),
      ],
    );
  }

  Future<void> _buildItinerary(BuildContext context) async {
    await openBuildItinerary(context, userId: userId);
    onChanged();
  }

  Future<void> _addTask(BuildContext context) async {
    await openAssignTask(context, userId: userId);
    onChanged();
  }
}
