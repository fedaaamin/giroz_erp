import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repository.dart';
import 'package:giroz_erp/features/hr/logic/cubit/attendance_tracking_state.dart';

class AttendanceTrackingCubit extends Cubit<AttendanceTrackingState> {
  AttendanceTrackingCubit({required HrRepository repository})
      : _repository = repository,
        super(const AttendanceTrackingState());

  final HrRepository _repository;

  Future<void> load({
    int? payrollId,
    int? departmentId,
  }) async {
    emit(
      state.copyWith(
        status: AttendanceTrackingStatus.loading,
        clearError: true,
      ),
    );
    try {
      final data = await _repository.getAttendanceTracking(
        payrollId: payrollId,
        departmentId: departmentId,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AttendanceTrackingStatus.ready,
          data: data,
          clearError: true,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AttendanceTrackingStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AttendanceTrackingStatus.failure,
          errorMessage: 'Failed to load attendance tracking',
        ),
      );
    }
  }
}
