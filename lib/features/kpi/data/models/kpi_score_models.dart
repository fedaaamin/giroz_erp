import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/api_response.dart';

/// List item from `GET /api/kpi-scores` or team scores.
class KpiScoreListItemModel {
  const KpiScoreListItemModel({
    required this.id,
    this.employeeId,
    this.employeeName,
    this.statusName,
    this.cycleStartDate,
    this.cycleEndDate,
    this.totalScore,
    this.employeeScore,
    this.managerScore,
  });

  final String id;
  final String? employeeId;
  final String? employeeName;
  final String? statusName;
  final DateTime? cycleStartDate;
  final DateTime? cycleEndDate;
  final int? totalScore;
  final int? employeeScore;
  final int? managerScore;

  factory KpiScoreListItemModel.fromJson(Map<String, dynamic> json) {
    return KpiScoreListItemModel(
      id: (json['Id'] ?? '').toString(),
      employeeId: json['EmployeeId']?.toString(),
      employeeName: json['EmployeeName']?.toString(),
      statusName: json['StatusName']?.toString(),
      cycleStartDate: _asDate(json['CycleStartDate']),
      cycleEndDate: _asDate(json['CycleEndDate']),
      totalScore: _asInt(json['TotalScore']),
      employeeScore: _asInt(json['EmployeeScore']),
      managerScore: _asInt(json['ManagerScore']),
    );
  }
}

class KpiScoreAttributeModel {
  const KpiScoreAttributeModel({
    required this.id,
    required this.name,
    this.nameAr,
    this.weight,
    this.minAcceptedScore,
    this.employeeScore,
    this.employeeScorePercent,
    this.employeeComment,
    this.managerScore,
    this.managerScorePercent,
    this.managerComment,
  });

  final String id;
  final String name;
  final String? nameAr;
  final int? weight;
  final int? minAcceptedScore;
  final int? employeeScore;
  final double? employeeScorePercent;
  final String? employeeComment;
  final int? managerScore;
  final double? managerScorePercent;
  final String? managerComment;

  String displayName(bool isAr) {
    if (isAr && (nameAr?.trim().isNotEmpty ?? false)) return nameAr!.trim();
    return name;
  }

  factory KpiScoreAttributeModel.fromJson(Map<String, dynamic> json) {
    return KpiScoreAttributeModel(
      id: (json['Id'] ?? '').toString(),
      name: (json['Name'] ?? '').toString(),
      nameAr: json['NameAr']?.toString(),
      weight: _asInt(json['Weight']),
      minAcceptedScore: _asInt(json['MinAcceptedScore']),
      employeeScore: _asInt(json['EmployeeScore']),
      employeeScorePercent: _asDouble(json['EmployeeScorePercent']),
      employeeComment: json['EmployeeComment']?.toString(),
      managerScore: _asInt(json['ManagerScore']),
      managerScorePercent: _asDouble(json['ManagerScorePercent']),
      managerComment: json['ManagerComment']?.toString(),
    );
  }
}

class KpiScoreCategoryModel {
  const KpiScoreCategoryModel({
    required this.id,
    required this.name,
    this.nameAr,
    this.totalWeight,
    this.attributes = const [],
  });

  final String id;
  final String name;
  final String? nameAr;
  final int? totalWeight;
  final List<KpiScoreAttributeModel> attributes;

  String displayName(bool isAr) {
    if (isAr && (nameAr?.trim().isNotEmpty ?? false)) return nameAr!.trim();
    return name;
  }

  factory KpiScoreCategoryModel.fromJson(Map<String, dynamic> json) {
    final raw = json['Attributes'];
    final attrs = <KpiScoreAttributeModel>[];
    if (raw is List) {
      for (final e in raw) {
        if (e is! Map) continue;
        attrs.add(
          KpiScoreAttributeModel.fromJson(Map<String, dynamic>.from(e)),
        );
      }
    }
    return KpiScoreCategoryModel(
      id: (json['Id'] ?? '').toString(),
      name: (json['Name'] ?? '').toString(),
      nameAr: json['NameAr']?.toString(),
      totalWeight: _asInt(json['TotalWeight']),
      attributes: attrs,
    );
  }
}

/// Detail from `GET /api/kpi-scores/{id}`.
class KpiScoreDetailModel {
  const KpiScoreDetailModel({
    required this.id,
    this.statusName,
    this.managerName,
    this.cycleStartDate,
    this.cycleEndDate,
    this.totalScore,
    this.totalEmployeeScore,
    this.totalManagerScore,
    this.feedback,
    this.canEdit = false,
    this.canSubmitFeedback = false,
    this.canConfirm = false,
    this.categories = const [],
  });

  final String id;
  final String? statusName;
  final String? managerName;
  final DateTime? cycleStartDate;
  final DateTime? cycleEndDate;
  final int? totalScore;
  final int? totalEmployeeScore;
  final int? totalManagerScore;
  final String? feedback;
  final bool canEdit;
  final bool canSubmitFeedback;
  final bool canConfirm;
  final List<KpiScoreCategoryModel> categories;

  factory KpiScoreDetailModel.fromJson(Map<String, dynamic> json) {
    final raw = json['Categories'];
    final cats = <KpiScoreCategoryModel>[];
    if (raw is List) {
      for (final e in raw) {
        if (e is! Map) continue;
        cats.add(
          KpiScoreCategoryModel.fromJson(Map<String, dynamic>.from(e)),
        );
      }
    }
    return KpiScoreDetailModel(
      id: (json['Id'] ?? '').toString(),
      statusName: json['StatusName']?.toString(),
      managerName: json['ManagerName']?.toString(),
      cycleStartDate: _asDate(json['CycleStartDate']),
      cycleEndDate: _asDate(json['CycleEndDate']),
      totalScore: _asInt(json['TotalScore']),
      totalEmployeeScore: _asInt(json['TotalEmployeeScore']),
      totalManagerScore: _asInt(json['TotalManagerScore']),
      feedback: json['Feedback']?.toString(),
      canEdit: json['CanEdit'] == true,
      canSubmitFeedback: json['CanSubmitFeedback'] == true,
      canConfirm: json['CanConfirm'] == true,
      categories: cats,
    );
  }
}

/// Parses `GET /api/kpi-scores` (and team list) envelopes:
/// `{ Success, Data: { Scores: [ ... ] } }`.
List<KpiScoreListItemModel> parseKpiScoresList(Object? body) {
  if (body == null) return const [];

  Object? data = body;
  if (body is Map) {
    final map = ApiEnvelope.unwrapNestedResult(
      Map<String, dynamic>.from(body),
    );
    final parsed = ApiResponse.fromJson(map, (raw) => raw);
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    data = parsed.data ?? map['Data'];
  }

  if (data is Map) {
    data = Map<String, dynamic>.from(data)['Scores'];
  }

  if (data is! List) return const [];

  final out = <KpiScoreListItemModel>[];
  for (final e in data) {
    if (e is! Map) continue;
    final item = KpiScoreListItemModel.fromJson(Map<String, dynamic>.from(e));
    if (item.id.isEmpty) continue;
    out.add(item);
  }
  return out;
}

int? _asInt(Object? v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

double? _asDouble(Object? v) {
  if (v == null) return null;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

DateTime? _asDate(Object? v) {
  if (v == null) return null;
  return DateTime.tryParse(v.toString());
}
