import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/tracker/logic/itinerary_stop_draft.dart';

class TrackerItineraryState extends Equatable {
  const TrackerItineraryState({
    this.userId,
    this.areaIds = const {},
    this.stops = const [],
    this.loadingStops = false,
    this.saving = false,
    this.errorMessage,
  });

  final String? userId;
  final Set<String> areaIds;
  final List<ItineraryStopDraft> stops;
  final bool loadingStops;
  final bool saving;
  final String? errorMessage;

  bool hasStop(String customerId) {
    return stops.any((stop) => stop.customerId == customerId);
  }

  TrackerItineraryState copyWith({
    String? userId,
    Set<String>? areaIds,
    List<ItineraryStopDraft>? stops,
    bool? loadingStops,
    bool? saving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TrackerItineraryState(
      userId: userId ?? this.userId,
      areaIds: areaIds ?? this.areaIds,
      stops: stops ?? this.stops,
      loadingStops: loadingStops ?? this.loadingStops,
      saving: saving ?? this.saving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    userId,
    areaIds,
    stops,
    loadingStops,
    saving,
    errorMessage,
  ];
}
