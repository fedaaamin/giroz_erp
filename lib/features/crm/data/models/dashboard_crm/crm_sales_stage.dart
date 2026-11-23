import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

import 'crm_analytics.dart';

class CrmSalesStage extends Equatable {
  const CrmSalesStage({
    required this.id,
    required this.percent,
    required this.colorValue,
    this.label = '',
    this.amount = 0,
    this.valueLabel = '',
  });

  /// closedWin | negotiation | lead | qualify — or API stage id
  final String id;
  final double percent;
  final double amount;
  final String valueLabel;
  final int colorValue;
  final String label;

  String get displayLabel => label.isNotEmpty ? label : id;

  String get displayValue =>
      valueLabel.isNotEmpty ? valueLabel : amount.toStringAsFixed(0);

  @override
  List<Object?> get props => [
    id,
    percent,
    amount,
    valueLabel,
    colorValue,
    label,
  ];
}

class StageRow {
  const StageRow({
    required this.id,
    required this.stageName,
    required this.value,
  });

  final String id;
  final String stageName;
  final double value;

  factory StageRow.fromJson(Map<String, dynamic> json) {
    return StageRow(
      id: jsonText(jsonAt(json, 'StageId')),
      stageName: jsonText(jsonAt(json, 'StageName')),
      value: jsonNumber(jsonAt(json, 'Value')),
    );
  }
}

const stageColors = <int>[
  0xFFF4C7A5,
  0xFFF3A6B8,
  0xFF1E4E8C,
  0xFF7EB8C9,
  0xFFE8A87C,
  0xFF6B8E6B,
  0xFFC4A4D4,
];

List<CrmSalesStage> mapStages(List<StageRow> rows) {
  final maxValue = rows.fold<double>(0, (m, r) => r.value > m ? r.value : m);
  return [
    for (var i = 0; i < rows.length; i++)
      CrmSalesStage(
        id: rows[i].id.isEmpty ? 'stage_$i' : rows[i].id,
        label: rows[i].stageName,
        amount: rows[i].value,
        valueLabel: compactAmount(rows[i].value),
        percent: maxValue <= 0 ? 0 : (rows[i].value / maxValue) * 100,
        colorValue: stageColors[i % stageColors.length],
      ),
  ];
}
