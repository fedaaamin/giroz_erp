import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/tracker/data/repos/tracker_repo.dart';
import 'package:giroz_erp/features/tracker/logic/cubit/tracker_printing_state.dart';

/// Thermal printer list, connection and print actions for posted documents.
class TrackerPrintingCubit extends Cubit<TrackerPrintingState> {
  TrackerPrintingCubit({required TrackerRepo repository})
    : _repository = repository,
      super(const TrackerPrintingState());

  final TrackerRepo _repository;

  Future<void> loadPrinters() async {
    try {
      final printers = await _repository.printers();
      if (!isClosed) emit(state.copyWith(printers: printers, clearError: true));
    } on TrackerFailure catch (failure) {
      _emitFailure(failure);
    }
  }

  Future<void> connectPrinter(String printerId) async {
    try {
      await _repository.connectPrinter(printerId);
      await loadPrinters();
    } on TrackerFailure catch (failure) {
      _emitFailure(failure);
    }
  }

  Future<void> printDocument(String documentUuid) async {
    emit(state.copyWith(busy: true, printed: false, clearError: true));
    try {
      await _repository.bluetoothPrint(documentUuid);
      if (!isClosed) emit(state.copyWith(busy: false, printed: true));
    } on TrackerFailure catch (failure) {
      _emitFailure(failure);
    }
  }

  /// Tells the backend one more copy was printed. Failures are non-blocking.
  Future<void> recordPrint(String documentUuid) async {
    try {
      await _repository.bumpPrintCount(documentUuid);
    } on TrackerFailure catch (failure) {
      debugPrint('Tracker print count failed: ${failure.message}');
    }
  }

  void _emitFailure(TrackerFailure failure) {
    if (isClosed) return;
    emit(state.copyWith(busy: false, errorMessage: failure.message));
  }
}
