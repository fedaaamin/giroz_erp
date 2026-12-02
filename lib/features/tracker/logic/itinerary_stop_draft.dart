import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';

/// One unsaved stop in the itinerary a supervisor is building.
class ItineraryStopDraft extends Equatable {
  const ItineraryStopDraft({
    required this.customerId,
    this.checklist = const [],
  });

  final String customerId;
  final List<TaskChecklistItem> checklist;

  ItineraryStopDraft copyWith({List<TaskChecklistItem>? checklist}) {
    return ItineraryStopDraft(
      customerId: customerId,
      checklist: checklist ?? this.checklist,
    );
  }

  @override
  List<Object?> get props => [
    customerId,
    checklist.map((item) => item.id).toList(),
  ];
}
