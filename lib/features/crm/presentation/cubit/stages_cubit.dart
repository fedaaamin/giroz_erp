import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/crm/domain/entities/stage_option.dart';
import 'package:giroz_erp/features/crm/domain/entities/stage_slot.dart';
import 'package:giroz_erp/features/crm/presentation/cubit/stages_state.dart';

class StagesCubit extends Cubit<StagesState> {
  StagesCubit() : super(const StagesState()) {
    load();
  }

  void load() {
    emit(
      StagesState(
        slots: [
          const StageSlot(
            id: 's1',
            number: 1,
            titleEn: 'Lead',
            titleAr: 'عميل محتمل',
            hours: 48,
            mappedOption: StageOption.lead,
          ),
          const StageSlot(
            id: 's2',
            number: 2,
            titleEn: 'First Action',
            titleAr: 'أول تواصل',
            hours: 20,
            mappedOption: StageOption.firstAct,
          ),
          const StageSlot(
            id: 's3',
            number: 3,
            titleEn: 'Quotation',
            titleAr: 'عرض',
            hours: 61,
            mappedOption: StageOption.quotation,
          ),
          const StageSlot(
            id: 's4',
            number: 4,
            titleEn: 'Second Action',
            titleAr: 'تواصل ثاني',
            hours: 36,
            mappedOption: StageOption.secondAct,
          ),
          const StageSlot(
            id: 's5',
            number: 5,
            titleEn: 'Negotiate',
            titleAr: 'تفاوض',
            hours: 72,
            mappedOption: StageOption.negotiate,
          ),
          const StageSlot(
            id: 's6',
            number: 6,
            titleEn: 'Closed Win',
            titleAr: 'غلق',
            hours: 48,
            mappedOption: StageOption.won,
          ),
          const StageSlot(
            id: 's7',
            number: 7,
            titleEn: 'Closed Lose',
            titleAr: 'خسارة',
            hours: 24,
            mappedOption: StageOption.lost,
          ),
        ],
      ),
    );
  }

  void setQuery(String query) {
    emit(state.copyWith(query: query, clearConflict: true, saved: false));
  }

  /// Options this slot may select: free options + its current value.
  List<StageOption> getAvailableOptionsForIndex(int stageIndex) {
    if (stageIndex < 0 || stageIndex >= state.slots.length) {
      return const [];
    }

    final takenByOthers = <StageOption>{};
    for (var i = 0; i < state.slots.length; i++) {
      if (i == stageIndex) continue;
      final option = state.slots[i].mappedOption;
      if (option != null) takenByOthers.add(option);
    }

    return StageOption.values
        .where((o) => !takenByOthers.contains(o))
        .toList(growable: false);
  }

  /// Whether [option] is already mapped by a different slot.
  bool isOptionTakenElsewhere(int stageIndex, StageOption option) {
    for (var i = 0; i < state.slots.length; i++) {
      if (i == stageIndex) continue;
      if (state.slots[i].mappedOption == option) return true;
    }
    return false;
  }

  /// Assigns a unique option to [stageIndex]. Returns `false` on conflict.
  bool assignOption(int stageIndex, StageOption? option) {
    if (stageIndex < 0 || stageIndex >= state.slots.length) return false;

    if (option != null && isOptionTakenElsewhere(stageIndex, option)) {
      emit(
        state.copyWith(
          lastConflictMessage: option.labelEn,
          saved: false,
        ),
      );
      return false;
    }

    final next = [
      for (var i = 0; i < state.slots.length; i++)
        if (i == stageIndex)
          option == null
              ? state.slots[i].copyWith(clearMappedOption: true)
              : state.slots[i].copyWith(mappedOption: option)
        else
          state.slots[i],
    ];

    emit(
      state.copyWith(
        slots: next,
        clearConflict: true,
        saved: false,
      ),
    );
    return true;
  }

  void clearConflict() {
    if (state.lastConflictMessage != null) {
      emit(state.copyWith(clearConflict: true));
    }
  }

  void updateSlotMeta({
    required String id,
    required String titleEn,
    required String titleAr,
    required int hours,
    int? number,
  }) {
    emit(
      state.copyWith(
        slots: [
          for (final s in state.slots)
            if (s.id == id)
              s.copyWith(
                titleEn: titleEn,
                titleAr: titleAr,
                hours: hours,
                number: number,
              )
            else
              s,
        ]..sort((a, b) => a.number.compareTo(b.number)),
        saved: false,
        clearConflict: true,
      ),
    );
  }

  void addSlot({
    required String titleEn,
    required String titleAr,
    required int hours,
    int? number,
  }) {
    final nextNumber = number ??
        (state.slots.isEmpty
            ? 1
            : state.slots.map((e) => e.number).reduce((a, b) => a > b ? a : b) +
                1);

    emit(
      state.copyWith(
        slots: [
          ...state.slots,
          StageSlot(
            id: 's${DateTime.now().millisecondsSinceEpoch}',
            number: nextNumber,
            titleEn: titleEn,
            titleAr: titleAr,
            hours: hours,
          ),
        ]..sort((a, b) => a.number.compareTo(b.number)),
        saved: false,
        clearConflict: true,
      ),
    );
  }

  void removeSlot(String id) {
    emit(
      state.copyWith(
        slots: state.slots.where((s) => s.id != id).toList(growable: false),
        saved: false,
        clearConflict: true,
      ),
    );
  }

  bool save() {
    if (!state.canSave) {
      emit(
        state.copyWith(
          lastConflictMessage: state.hasEmptyMappings ? 'empty' : 'duplicate',
          saved: false,
        ),
      );
      return false;
    }

    emit(state.copyWith(saved: true, clearConflict: true));
    return true;
  }
}
