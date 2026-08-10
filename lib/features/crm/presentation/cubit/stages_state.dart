import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/crm/domain/entities/stage_option.dart';
import 'package:giroz_erp/features/crm/domain/entities/stage_slot.dart';

class StagesState extends Equatable {
  const StagesState({
    this.slots = const [],
    this.query = '',
    this.lastConflictMessage,
    this.saved = false,
  });

  final List<StageSlot> slots;
  final String query;
  final String? lastConflictMessage;
  final bool saved;

  bool get hasEmptyMappings =>
      slots.any((s) => s.mappedOption == null);

  bool get hasDuplicateMappings {
    final seen = <StageOption>{};
    for (final slot in slots) {
      final option = slot.mappedOption;
      if (option == null) continue;
      if (!seen.add(option)) return true;
    }
    return false;
  }

  bool get canSave =>
      slots.isNotEmpty && !hasEmptyMappings && !hasDuplicateMappings;

  List<StageSlot> get visibleSlots {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return slots;
    return slots
        .where(
          (s) =>
              s.titleEn.toLowerCase().contains(q) ||
              s.titleAr.contains(query.trim()) ||
              '${s.number}'.contains(q) ||
              (s.mappedOption?.labelEn.toLowerCase().contains(q) ?? false),
        )
        .toList(growable: false);
  }

  StagesState copyWith({
    List<StageSlot>? slots,
    String? query,
    String? lastConflictMessage,
    bool clearConflict = false,
    bool? saved,
  }) {
    return StagesState(
      slots: slots ?? this.slots,
      query: query ?? this.query,
      lastConflictMessage:
          clearConflict ? null : (lastConflictMessage ?? this.lastConflictMessage),
      saved: saved ?? this.saved,
    );
  }

  @override
  List<Object?> get props => [slots, query, lastConflictMessage, saved];
}
