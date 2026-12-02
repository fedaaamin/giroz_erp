import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';

class TrackerCustomersState extends Equatable {
  const TrackerCustomersState({
    this.status = TrackerLoadStatus.initial,
    this.customers = const [],
    this.errorMessage,
  });

  final TrackerLoadStatus status;
  final List<Customer> customers;
  final String? errorMessage;

  bool get isLoading => status == TrackerLoadStatus.loading;

  @override
  List<Object?> get props => [status, customers, errorMessage];
}
