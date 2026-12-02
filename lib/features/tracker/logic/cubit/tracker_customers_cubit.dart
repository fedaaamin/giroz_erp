import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/data/repos/tracker_repo.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_customers_state.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_load_status.dart';

/// Customer catalog the supervisor picks from (assign task, build itinerary).
class TrackerCustomersCubit extends Cubit<TrackerCustomersState> {
  TrackerCustomersCubit({required TrackerRepo repository})
    : _repository = repository,
      super(const TrackerCustomersState());

  final TrackerRepo _repository;

  Future<void> load() async {
    emit(const TrackerCustomersState(status: TrackerLoadStatus.loading));
    try {
      final customers = await _repository.listCustomers();
      if (isClosed) return;
      emit(
        TrackerCustomersState(
          status: TrackerLoadStatus.success,
          customers: customers,
        ),
      );
    } on TrackerFailure catch (failure) {
      if (isClosed) return;
      emit(
        TrackerCustomersState(
          status: TrackerLoadStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
