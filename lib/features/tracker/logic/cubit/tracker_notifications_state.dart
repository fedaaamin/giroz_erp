import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';

class TrackerNotificationsState extends Equatable {
  const TrackerNotificationsState({
    this.status = TrackerLoadStatus.initial,
    this.notifications = const [],
    this.audience = '',
    this.errorMessage,
  });

  final TrackerLoadStatus status;
  final List<AppNotification> notifications;

  /// `supervisor` or `salesman`.
  final String audience;
  final String? errorMessage;

  bool get isLoading => status == TrackerLoadStatus.loading;

  int get unreadCount => notifications.where((item) => !item.read).length;

  TrackerNotificationsState copyWith({
    TrackerLoadStatus? status,
    List<AppNotification>? notifications,
    String? audience,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TrackerNotificationsState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      audience: audience ?? this.audience,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, notifications, audience, errorMessage];
}
