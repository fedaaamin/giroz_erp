import 'package:giroz_erp/features/hr/data/models/attendance_tracking_model.dart';

enum AttendanceTrackingStatus { initial, loading, ready, failure }

class AttendanceTrackingState {
  const AttendanceTrackingState({
    this.status = AttendanceTrackingStatus.initial,
    this.data = const AttendanceTrackingModel(),
    this.errorMessage,
  });

  final AttendanceTrackingStatus status;
  final AttendanceTrackingModel data;
  final String? errorMessage;

  AttendanceTrackingState copyWith({
    AttendanceTrackingStatus? status,
    AttendanceTrackingModel? data,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AttendanceTrackingState(
      status: status ?? this.status,
      data: data ?? this.data,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
