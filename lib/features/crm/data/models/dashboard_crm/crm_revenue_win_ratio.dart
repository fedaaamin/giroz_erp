import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

class CrmRevenueWinRatio extends Equatable {
  const CrmRevenueWinRatio({
    required this.percent,
    required this.dealsWon,
    required this.dealsLost,
  });

  final double percent;
  final String dealsWon;
  final String dealsLost;

  @override
  List<Object?> get props => [percent, dealsWon, dealsLost];
}

class ClosedRow {
  const ClosedRow({
    required this.value,

    required this.isClosedWinStage,
    required this.isClosedLoseStage,
  });

  final double value;

  final bool isClosedWinStage;
  final bool isClosedLoseStage;

  factory ClosedRow.fromJson(Map<String, dynamic> json) {
    return ClosedRow(
      value: jsonNumber(jsonAt(json, 'Value')),
      isClosedWinStage: jsonFlag(jsonAt(json, 'IsClosedWinStage')),
      isClosedLoseStage: jsonFlag(jsonAt(json, 'IsClosedLoseStage')),
    );
  }
}
