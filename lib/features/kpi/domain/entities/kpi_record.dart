import 'package:equatable/equatable.dart';

enum KpiStatus {
  pendingManager,
  pendingEmployee,
  confirmed,
}

class KpiRecord extends Equatable {
  const KpiRecord({
    required this.id,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.title = 'Attendance Performance',
    this.managerName = 'Seif',
    this.total,
    this.employeeScore,
    this.managerScore,
    this.targetScore = 180,
    this.currentScore = 156,
    this.progressPercent = 0.75,
    this.targetType = 'Employee',
    this.description = '',
  });

  final String id;
  final DateTime startDate;
  final DateTime endDate;
  final KpiStatus status;
  final String title;
  final String managerName;
  final int? total;
  final int? employeeScore;
  final int? managerScore;
  final double targetScore;
  final double currentScore;
  final double progressPercent;
  final String targetType;
  final String description;

  @override
  List<Object?> get props => [
        id,
        startDate,
        endDate,
        status,
        title,
        managerName,
        total,
        employeeScore,
        managerScore,
        targetScore,
        currentScore,
        progressPercent,
        targetType,
        description,
      ];
}
