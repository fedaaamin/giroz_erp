import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/tasks/data/models/task_dashboard_widget_item.dart';
import 'package:giroz_erp/features/tasks/data/models/task_status_summary.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_dashboard_repository.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/tasks_dashboard_state.dart';

class TasksDashboardCubit extends Cubit<TasksDashboardState> {
  TasksDashboardCubit({required TasksDashboardRepository repository})
    : _repository = repository,
      super(const TasksDashboardState());

  final TasksDashboardRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(status: TasksDashboardStatus.loading, clearError: true),
    );

    try {
      final statusesFuture = _repository.getStatuses(
        pageNumber: 1,
        pageSize: 50,
      );
      final recentFuture = _repository.getRecent();
      final openedFuture = _repository.getOpened();
      final overdueFuture = _repository.getOverdue();

      final PagedTaskStatusSummaries statusesPage = await statusesFuture;
      final List<TaskDashboardWidgetItem> recent = await recentFuture;
      final List<TaskDashboardWidgetItem> opened = await openedFuture;
      final List<TaskDashboardWidgetItem> overdue = await overdueFuture;

      if (isClosed) return;

      emit(
        state.copyWith(
          status: TasksDashboardStatus.ready,
          statuses: statusesPage.items,
          recent: recent,
          opened: opened,
          overdue: overdue,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TasksDashboardStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: TasksDashboardStatus.failure,
          errorMessage: 'Failed to load dashboard',
        ),
      );
    }
  }

  Future<void> refresh() => load();
}
