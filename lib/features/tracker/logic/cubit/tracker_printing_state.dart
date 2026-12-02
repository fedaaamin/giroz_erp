import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';

/// Bluetooth thermal printers and print progress.
class TrackerPrintingState extends Equatable {
  const TrackerPrintingState({
    this.printers = const [],
    this.busy = false,
    this.errorMessage,
    this.printed = false,
  });

  final List<DemoPrinter> printers;
  final bool busy;
  final String? errorMessage;

  /// True after the last document was sent to the printer.
  final bool printed;

  TrackerPrintingState copyWith({
    List<DemoPrinter>? printers,
    bool? busy,
    String? errorMessage,
    bool? printed,
    bool clearError = false,
  }) {
    return TrackerPrintingState(
      printers: printers ?? this.printers,
      busy: busy ?? this.busy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      printed: printed ?? this.printed,
    );
  }

  @override
  List<Object?> get props => [printers, busy, errorMessage, printed];
}
