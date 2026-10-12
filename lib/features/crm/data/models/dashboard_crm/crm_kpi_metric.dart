import 'package:equatable/equatable.dart';


class CrmKpiMetric extends Equatable {
  const CrmKpiMetric({
    required this.id,
    required this.value,

  });

  /// targeted | closed | pipeline | rate
  final String id;
  final String value;

  @override
  List<Object?> get props => [id, value];
}