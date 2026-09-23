import 'package:flutter/foundation.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';

enum RequestFieldDataType { text, date, number, file, unknown }

/// Field schema from request type `Fields[]`.
class RequestTypeFieldModel {
  const RequestTypeFieldModel({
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

  factory RequestTypeFieldModel.fromJson(Map<String, dynamic> json) {
    bool asBool(Object? v) => v == true || v?.toString().toLowerCase() == 'true';

    final rawType =
        (json['DataType'] ?? json['dataType'] ?? 'text').toString().trim();
    final dataType = switch (rawType.toLowerCase()) {
      'text' || 'string' || 'textarea' => RequestFieldDataType.text,
      'date' || 'datetime' => RequestFieldDataType.date,
      'number' || 'int' || 'integer' || 'decimal' || 'double' =>
        RequestFieldDataType.number,
      'file' || 'attachment' || 'upload' => RequestFieldDataType.file,
      _ => RequestFieldDataType.unknown,
    };

    return RequestTypeFieldModel(
      fieldName: (json['FieldName'] ?? json['fieldName'] ?? '').toString().trim(),
      propertyName:
          (json['PropertyName'] ?? json['propertyName'] ?? '').toString().trim(),
      dataType: dataType,
      isVisible: asBool(json['IsVisible'] ?? json['isVisible'] ?? true),
      isRequired: asBool(json['IsRequired'] ?? json['isRequired'] ?? false),
      minValue: (json['MinValue'] ?? json['minValue'])?.toString(),
      maxValue: (json['MaxValue'] ?? json['maxValue'])?.toString(),
      pattern: (json['Pattern'] ?? json['pattern'])?.toString(),
    );
  }
}

/// Request type from `GET /api/requests/types`.
class RequestTypeInfoModel {
  const RequestTypeInfoModel({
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
  final List<RequestTypeFieldModel> fields;
  final bool requiresDateRange;
  final bool requiresAmount;
  final bool requiresTime;

  List<RequestTypeFieldModel> get visibleFields =>
      fields.where((f) => f.isVisible && f.propertyName.isNotEmpty).toList();

  factory RequestTypeInfoModel.fromJson(Map<String, dynamic> json) {
    bool asBool(Object? v) => v == true || v?.toString().toLowerCase() == 'true';

    final id = _asInt(
          json['Id'] ??
              json['id'] ??
              json['RequestType'] ??
              json['requestType'] ??
              json['TypeId'] ??
              json['typeId'] ??
              json['Value'] ??
              json['value'],
        ) ??
        0;

    final name = (json['Name'] ??
            json['name'] ??
            json['RequestTypeName'] ??
            json['requestTypeName'] ??
            json['Title'] ??
            json['title'] ??
            json['DisplayName'] ??
            json['displayName'] ??
            '')
        .toString()
        .trim();

    final rawFields = json['Fields'] ?? json['fields'];
    final fields = <RequestTypeFieldModel>[];
    if (rawFields is List) {
      for (final e in rawFields) {
        if (e is! Map) continue;
        final field = RequestTypeFieldModel.fromJson(
          Map<String, dynamic>.from(e),
        );
        if (field.propertyName.isEmpty) continue;
        fields.add(field);
      }
    }

    return RequestTypeInfoModel(
      id: id,
      name: name,
      description: (json['Description'] ?? json['description'])?.toString(),
      fields: fields,
      requiresDateRange: asBool(
        json['RequiresDateRange'] ?? json['requiresDateRange'],
      ),
      requiresAmount: asBool(json['RequiresAmount'] ?? json['requiresAmount']),
      requiresTime: asBool(json['RequiresTime'] ?? json['requiresTime']),
    );
  }

  static int? _asInt(Object? v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    final s = v.toString().trim();
    final n = int.tryParse(s);
    if (n != null) return n;
    return _enumNameToId[s.toLowerCase().replaceAll(RegExp(r'[\s_]'), '')];
  }

  static const _enumNameToId = <String, int>{
    'annualleave': 1,
    'vacation': 1,
    'sickleave': 2,
    'loan': 5,
    'salaryadvance': 5,
    'externaltask': 8,
    'earlyleave': 9,
    'latearrival': 10,
    'resignation': 13,
    'other': 14,
    'permission': 14,
  };
}

/// Parses `/api/requests/types` body (envelope or bare list).
List<RequestTypeInfoModel> parseRequestTypesResponse(Object? body) {
  if (body == null) return const [];

  Object? data = body;

  if (body is Map) {
    final map = Map<String, dynamic>.from(body);
    final successRaw = map['Success'] ?? map['success'];
    final explicitFail = successRaw == false ||
        successRaw?.toString().toLowerCase() == 'false';

    data = map['Data'] ??
        map['data'] ??
        map['Items'] ??
        map['items'] ??
        map['Result'] ??
        map['result'];

    if (data is Map) {
      final nested = Map<String, dynamic>.from(data);
      final nestedFail = nested['Success'] == false ||
          nested['success']?.toString().toLowerCase() == 'false';
      if (nestedFail) {
        final message = (nested['Message'] ??
                nested['message'] ??
                'Failed to load request types')
            .toString();
        throw ApiException(
          message: message,
          errors: _errorsOf(nested),
        );
      }
      data = nested['Items'] ??
          nested['items'] ??
          nested['\$values'] ??
          nested['Types'] ??
          nested['types'] ??
          nested['Data'] ??
          nested['data'];
    }

    if (explicitFail && data == null) {
      final message =
          (map['Message'] ?? map['message'] ?? 'Failed to load request types')
              .toString();
      throw ApiException(
        message: message,
        errors: _errorsOf(map),
      );
    }
  }

  if (data is! List) {
    if (kDebugMode) {
      debugPrint('request types: unexpected body=$body');
    }
    return const [];
  }

  final out = <RequestTypeInfoModel>[];
  for (final e in data) {
    Map<String, dynamic>? map;
    if (e is Map<String, dynamic>) {
      map = e;
    } else if (e is Map) {
      map = Map<String, dynamic>.from(e);
    }
    if (map == null) continue;
    final item = RequestTypeInfoModel.fromJson(map);
    if (item.name.isEmpty) continue;
    if (item.id == 0) {
      out.add(
        RequestTypeInfoModel(
          id: item.name.hashCode.abs() % 9000 + 1000,
          name: item.name,
          description: item.description,
          fields: item.fields,
          requiresDateRange: item.requiresDateRange,
          requiresAmount: item.requiresAmount,
          requiresTime: item.requiresTime,
        ),
      );
    } else {
      out.add(item);
    }
  }

  if (kDebugMode) {
    debugPrint('request types parsed: ${out.length}');
  }
  return out;
}

List<String> _errorsOf(Map<String, dynamic> map) {
  final raw = map['Errors'] ?? map['errors'];
  if (raw is! List) return const [];
  return raw.map((e) => e.toString()).toList();
}
