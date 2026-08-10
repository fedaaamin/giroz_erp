import 'package:giroz_erp/features/crm/domain/entities/stage_option.dart';

/// One configurable stage row on the Stages Configuration page.
class StageSlot {
  const StageSlot({
    required this.id,
    required this.number,
    required this.titleEn,
    required this.titleAr,
    required this.hours,
    this.mappedOption,
  });

  final String id;
  final int number;
  final String titleEn;
  final String titleAr;
  final int hours;
  final StageOption? mappedOption;

  StageSlot copyWith({
    int? number,
    String? titleEn,
    String? titleAr,
    int? hours,
    StageOption? mappedOption,
    bool clearMappedOption = false,
  }) {
    return StageSlot(
      id: id,
      number: number ?? this.number,
      titleEn: titleEn ?? this.titleEn,
      titleAr: titleAr ?? this.titleAr,
      hours: hours ?? this.hours,
      mappedOption:
          clearMappedOption ? null : (mappedOption ?? this.mappedOption),
    );
  }
}
