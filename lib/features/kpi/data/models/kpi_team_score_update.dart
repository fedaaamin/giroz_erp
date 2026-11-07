class KpiTeamScoreAttributeUpdate {
  const KpiTeamScoreAttributeUpdate({
    required this.id,
    this.employeeScore,
    this.employeeComment,
    this.managerScore,
    this.managerComment,
  });

  final String id;
  final int? employeeScore;
  final String? employeeComment;
  final int? managerScore;
  final String? managerComment;

  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'EmployeeScore': employeeScore,
      'EmployeeComment': employeeComment,
      'ManagerScore': managerScore,
      'ManagerComment': managerComment,
    };
  }
}

class KpiTeamScoreUpdateRequest {
  const KpiTeamScoreUpdateRequest({
    required this.isDraft,
    required this.attributes,
  });

  final bool isDraft;
  final List<KpiTeamScoreAttributeUpdate> attributes;

  Map<String, dynamic> toJson() {
    return {
      'IsDraft': isDraft,
      'Attributes': [
        for (final attribute in attributes) attribute.toJson(),
      ],
    };
  }
}
