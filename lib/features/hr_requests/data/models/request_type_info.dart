import 'package:equatable/equatable.dart';

enum RequestFieldDataType { text, date, number, file, unknown }

class RequestTypeField extends Equatable {
  const RequestTypeField({
    required this.fieldName,
    required this.propertyName,
    required this.dataType,
    this.isVisible = true,
    this.isRequired = false,
    this.minValue,
    this.maxValue,
    this.pattern,
  });

  final String fieldName;
  final String propertyName;
  final RequestFieldDataType dataType;
  final bool isVisible;
  final bool isRequired;
  final String? minValue;
  final String? maxValue;
  final String? pattern;

  @override
  List<Object?> get props => [
        fieldName,
        propertyName,
        dataType,
        isVisible,
        isRequired,
        minValue,
        maxValue,
        pattern,
      ];
}

class RequestTypeInfo extends Equatable {
  const RequestTypeInfo({
    required this.id,
    required this.name,
    this.description,
    this.fields = const [],
    this.requiresDateRange = false,
    this.requiresAmount = false,
    this.requiresTime = false,
  });

  final int id;
  final String name;
  final String? description;
  final List<RequestTypeField> fields;
  final bool requiresDateRange;
  final bool requiresAmount;
  final bool requiresTime;

  List<RequestTypeField> get visibleFields =>
      fields.where((f) => f.isVisible && f.propertyName.isNotEmpty).toList();

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        fields,
        requiresDateRange,
        requiresAmount,
        requiresTime,
      ];
}
