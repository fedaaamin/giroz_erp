import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

class DashboardDatePreset extends Equatable {
  const DashboardDatePreset({required this.key, required this.label});

  final String key;
  final String label;

  factory DashboardDatePreset.fromJson(Map<String, dynamic> json) {
    return DashboardDatePreset(
      key: jsonText(jsonAt(json, 'Key')),
      label: jsonText(jsonAt(json, 'Label')),
    );
  }

  @override
  List<Object?> get props => [key, label];
}
