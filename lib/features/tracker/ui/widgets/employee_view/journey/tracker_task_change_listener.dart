import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_tasks_cubit.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_tasks_state.dart';

/// Calls [onChanged] when the supervisor assigns/changes tasks or the itinerary.
class TrackerTaskChangeListener extends StatelessWidget {
  const TrackerTaskChangeListener({
    super.key,
    required this.onChanged,
    required this.child,
  });

  final VoidCallback onChanged;
  final Widget child;

  static String _signature(TrackerTasksState state) {
    final taskIds = state.tasks.map((task) => task.id).join(',');
    final stops = state.journey
        .map((stop) => '${stop.customerId}:${stop.checklist.length}')
        .join(',');
    return '$taskIds|$stops';
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TrackerTasksCubit, TrackerTasksState>(
      listenWhen: (previous, current) =>
          _signature(previous) != _signature(current),
      listener: (context, state) => onChanged(),
      child: child,
    );
  }
}
