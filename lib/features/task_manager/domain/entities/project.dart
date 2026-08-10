import 'package:equatable/equatable.dart';

class Project extends Equatable {
  const Project({
    required this.id,
    required this.name,
    required this.owner,
    required this.status,
    required this.progress,
    required this.startDate,
  });

  final String id;
  final String name;
  final String owner;
  final String status;
  final double progress;
  final DateTime startDate;

  Project copyWith({
    String? id,
    String? name,
    String? owner,
    String? status,
    double? progress,
    DateTime? startDate,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      owner: owner ?? this.owner,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      startDate: startDate ?? this.startDate,
    );
  }

  @override
  List<Object?> get props => [id, name, owner, status, progress, startDate];
}
