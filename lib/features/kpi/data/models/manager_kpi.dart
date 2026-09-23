import 'package:equatable/equatable.dart';

const Object _unset = Object();

class ManagerKpiAttribute extends Equatable {
  const ManagerKpiAttribute({
    required this.id,
    required this.name,
    this.description = '',
    this.weight,
    this.minAcceptedScore,
    this.employeeScore,
    this.employeeScorePercent,
    this.employeeComment = '',
    this.managerScore,
    this.managerScorePercent,
    this.managerComment = '',
  });

  final String id;
  final String name;
  final String description;
  final int? weight;
  final int? minAcceptedScore;
  final int? employeeScore;
  final double? employeeScorePercent;
  final String employeeComment;
  final int? managerScore;
  final double? managerScorePercent;
  final String managerComment;

  ManagerKpiAttribute copyWith({
    String? id,
    String? name,
    String? description,
    int? weight,
    int? minAcceptedScore,
    int? employeeScore,
    double? employeeScorePercent,
    String? employeeComment,
    Object? managerScore = _unset,
    Object? managerScorePercent = _unset,
    String? managerComment,
  }) {
    return ManagerKpiAttribute(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      weight: weight ?? this.weight,
      minAcceptedScore: minAcceptedScore ?? this.minAcceptedScore,
      employeeScore: employeeScore ?? this.employeeScore,
      employeeScorePercent: employeeScorePercent ?? this.employeeScorePercent,
      employeeComment: employeeComment ?? this.employeeComment,
      managerScore: identical(managerScore, _unset)
          ? this.managerScore
          : managerScore as int?,
      managerScorePercent: identical(managerScorePercent, _unset)
          ? this.managerScorePercent
          : managerScorePercent as double?,
      managerComment: managerComment ?? this.managerComment,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        weight,
        minAcceptedScore,
        employeeScore,
        employeeScorePercent,
        employeeComment,
        managerScore,
        managerScorePercent,
        managerComment,
      ];
}

class ManagerKpiCategory extends Equatable {
  const ManagerKpiCategory({
    required this.id,
    required this.name,
    this.totalWeight,
    this.attributes = const [],
  });

  final String id;
  final String name;
  final int? totalWeight;
  final List<ManagerKpiAttribute> attributes;

  ManagerKpiCategory copyWith({
    String? id,
    String? name,
    int? totalWeight,
    List<ManagerKpiAttribute>? attributes,
  }) {
    return ManagerKpiCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      totalWeight: totalWeight ?? this.totalWeight,
      attributes: attributes ?? this.attributes,
    );
  }

  @override
  List<Object?> get props => [id, name, totalWeight, attributes];
}

class ManagerKpiScore extends Equatable {
  const ManagerKpiScore({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.statusName,
    this.totalScore,
    this.totalEmployeeScore,
    this.totalManagerScore,
    this.confirmed = false,
    this.categories = const [],
  });

  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final String statusName;
  final int? totalScore;
  final int? totalEmployeeScore;
  final int? totalManagerScore;
  final bool confirmed;
  final List<ManagerKpiCategory> categories;

  ManagerKpiScore copyWith({
    String? id,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    String? statusName,
    int? totalScore,
    int? totalEmployeeScore,
    int? totalManagerScore,
    bool? confirmed,
    List<ManagerKpiCategory>? categories,
  }) {
    return ManagerKpiScore(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      statusName: statusName ?? this.statusName,
      totalScore: totalScore ?? this.totalScore,
      totalEmployeeScore: totalEmployeeScore ?? this.totalEmployeeScore,
      totalManagerScore: totalManagerScore ?? this.totalManagerScore,
      confirmed: confirmed ?? this.confirmed,
      categories: categories ?? this.categories,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        startDate,
        endDate,
        statusName,
        totalScore,
        totalEmployeeScore,
        totalManagerScore,
        confirmed,
        categories,
      ];
}

class ManagerKpiEmployee extends Equatable {
  const ManagerKpiEmployee({
    required this.id,
    required this.name,
    this.department = '',
    this.position = '',
    this.scores = const [],
  });

  final String id;
  final String name;
  final String department;
  final String position;
  final List<ManagerKpiScore> scores;

  /// Newest score first.
  List<ManagerKpiScore> get scoresNewestFirst {
    final list = [...scores]..sort((a, b) => b.endDate.compareTo(a.endDate));
    return list;
  }

  String? get latestScoreId {
    final list = scoresNewestFirst;
    return list.isEmpty ? null : list.first.id;
  }

  ManagerKpiEmployee copyWith({
    String? id,
    String? name,
    String? department,
    String? position,
    List<ManagerKpiScore>? scores,
  }) {
    return ManagerKpiEmployee(
      id: id ?? this.id,
      name: name ?? this.name,
      department: department ?? this.department,
      position: position ?? this.position,
      scores: scores ?? this.scores,
    );
  }

  @override
  List<Object?> get props => [id, name, department, position, scores];
}
