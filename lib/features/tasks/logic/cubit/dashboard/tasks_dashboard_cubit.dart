import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/tasks/data/models/board/task_status_summary.dart';
import 'package:giroz_erp/features/tasks/data/repos/tasks_dashboard_repository.dart';
import 'package:giroz_erp/features/tasks/logic/cubit/dashboard/tasks_dashboard_state.dart';

class TasksDashboardCubit extends Cubit<TasksDashboardState> {
  TasksDashboardCubit({required TasksDashboardRepository repository})
    : _repository = repository,
      super(const TasksDashboardState());

  final TasksDashboardRepository _repository;

  static const defaultWidgetCount = 5;
  static const widgetCountStep = 5;
  static const maxWidgetCount = 50;

  Future<void> load({int? count}) async {
    final widgetCount = count ?? state.widgetCount;
    emit(
      state.copyWith(
        status: TasksDashboardStatus.loading,
        widgetCount: widgetCount,
        clearError: true,
      ),
    );

    try {
      final statusesFuture = _repository.getStatuses(
        pageNumber: 1,
        pageSize: 50,
      );
      final widgetsFuture = _repository.getWidgets(count: widgetCount);

      final PagedTaskStatusSummaries statusesPage = await statusesFuture;
      final widgets = await widgetsFuture;

      if (isClosed) return;

      emit(
        state.copyWith(
          status: TasksDashboardStatus.ready,
          widgetCount: widgetCount,
          statuses: statusesPage.items,
          recent: widgets.recent,
          opened: widgets.opened,
          overdue: widgets.overdue,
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

  Future<void> refresh() => load(count: state.widgetCount);

  Future<void> increaseWidgetCount() async {
    final next = (state.widgetCount + widgetCountStep).clamp(
      defaultWidgetCount,
      maxWidgetCount,
    );
    if (next == state.widgetCount) return;
    await load(count: next);
  }

  Future<void> decreaseWidgetCount() async {
    final next = (state.widgetCount - widgetCountStep).clamp(
      defaultWidgetCount,
      maxWidgetCount,
    );
    if (next == state.widgetCount) return;
    await load(count: next);
  }

  Future<void> resetWidgetCount() async {
    if (state.widgetCount <= defaultWidgetCount) return;
    await load(count: defaultWidgetCount);
  }
}
