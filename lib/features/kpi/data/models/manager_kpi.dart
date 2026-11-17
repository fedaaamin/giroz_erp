import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/kpi/data/models/kpi_score_models.dart';

class ManagerKpiScore extends Equatable {
  const ManagerKpiScore({
    required this.id,
    required this.startDate,
    required this.endDate,
    required this.statusName,
    this.totalScore,
    this.totalEmployeeScore,
    this.totalManagerScore,
  });

  final String id;
  final DateTime startDate;
  final DateTime endDate;
  final String statusName;
  final int? totalScore;
  final int? totalEmployeeScore;
  final int? totalManagerScore;

  factory ManagerKpiScore.fromListItem(KpiScoreListItemModel item) {
    final start = item.cycleStartDate ?? DateTime.fromMillisecondsSinceEpoch(0);
    final end = item.cycleEndDate ?? start;
    return ManagerKpiScore(
      id: item.id,
      startDate: start,
      endDate: end,
      statusName: item.statusName ?? '',
      totalScore: item.totalScore,
      totalEmployeeScore: item.employeeScore,
      totalManagerScore: item.managerScore,
    );
  }

  ManagerKpiScore copyWith({
    String? id,
    DateTime? startDate,
    DateTime? endDate,
    String? statusName,
    int? totalScore,
    int? totalEmployeeScore,
    int? totalManagerScore,
  }) {
    return ManagerKpiScore(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      statusName: statusName ?? this.statusName,
      totalScore: totalScore ?? this.totalScore,
      totalEmployeeScore: totalEmployeeScore ?? this.totalEmployeeScore,
      totalManagerScore: totalManagerScore ?? this.totalManagerScore,
    );
  }

  @override
  List<Object?> get props => [
        id,
        startDate,
        endDate,
        statusName,
        totalScore,
        totalEmployeeScore,
        totalManagerScore,
      ];
}

class ManagerKpiEmployee extends Equatable {
  const ManagerKpiEmployee({
    required this.id,
    required this.name,
    this.scores = const [],
  });

  final String id;
  final String name;
  final List<ManagerKpiScore> scores;

  /// Newest score first.
  List<ManagerKpiScore> get scoresNewestFirst {
    final list = [...scores]..sort((a, b) => b.endDate.compareTo(a.endDate));
    return list;
  }

  ManagerKpiEmployee copyWith({
    String? id,
    String? name,
    List<ManagerKpiScore>? scores,
  }) {
    return ManagerKpiEmployee(
      id: id ?? this.id,
      name: name ?? this.name,
      scores: scores ?? this.scores,
    );
  }

  @override
  List<Object?> get props => [id, name, scores];
}
