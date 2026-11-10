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
    this.description,
    this.descriptionAr,
    this.weight,
    this.minAcceptedScore,
    this.employeeScore,
    this.employeeScorePercent,
    this.employeeComment,
    this.managerScore,
    this.managerScorePercent,
    this.managerComment,
    this.isEditable = false,
  });

  final String id;
  final String name;
  final String? nameAr;
  final String? description;
  final String? descriptionAr;
  final int? weight;
  final int? minAcceptedScore;
  final int? employeeScore;
  final double? employeeScorePercent;
  final String? employeeComment;
  final int? managerScore;
  final double? managerScorePercent;
  final String? managerComment;
  final bool isEditable;

  String displayName(bool isAr) {
    if (isAr && (nameAr?.trim().isNotEmpty ?? false)) return nameAr!.trim();
    return name;
  }

  factory KpiScoreAttributeModel.fromJson(Map<String, dynamic> json) {
    return KpiScoreAttributeModel(
      id: (json['Id'] ?? json['id'] ?? '').toString(),
      name: (json['Name'] ?? json['name'] ?? '').toString(),
      nameAr: (json['NameAr'] ?? json['nameAr'])?.toString(),
      description: (json['Description'] ?? json['description'])?.toString(),
      descriptionAr:
          (json['DescriptionAr'] ?? json['descriptionAr'])?.toString(),
      weight: _asInt(json['Weight'] ?? json['weight']),
      minAcceptedScore:
          _asInt(json['MinAcceptedScore'] ?? json['minAcceptedScore']),
      employeeScore: _asInt(json['EmployeeScore'] ?? json['employeeScore']),
      employeeScorePercent: _asDouble(
        json['EmployeeScorePercent'] ?? json['employeeScorePercent'],
      ),
      employeeComment:
          (json['EmployeeComment'] ?? json['employeeComment'])?.toString(),
      managerScore: _asInt(json['ManagerScore'] ?? json['managerScore']),
      managerScorePercent: _asDouble(
        json['ManagerScorePercent'] ?? json['managerScorePercent'],
      ),
      managerComment:
          (json['ManagerComment'] ?? json['managerComment'])?.toString(),
      isEditable: json['IsEditable'] == true ||
          json['isEditable']?.toString().toLowerCase() == 'true',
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
    final raw = json['Attributes'] ?? json['attributes'];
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
      id: (json['Id'] ?? json['id'] ?? '').toString(),
      name: (json['Name'] ?? json['name'] ?? '').toString(),
      nameAr: (json['NameAr'] ?? json['nameAr'])?.toString(),
      totalWeight: _asInt(json['TotalWeight'] ?? json['totalWeight']),
      attributes: attrs,
    );
  }
}

/// Detail from `GET /api/kpi-scores/{id}`.
class KpiScoreDetailModel {
  const KpiScoreDetailModel({
    required this.id,
    this.status,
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
  final int? status;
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
    final raw = json['Categories'] ?? json['categories'];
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
      id: (json['Id'] ?? json['id'] ?? '').toString(),
      status: _asInt(json['Status'] ?? json['status']),
      statusName: (json['StatusName'] ?? json['statusName'])?.toString(),
      managerName: (json['ManagerName'] ?? json['managerName'])?.toString(),
      cycleStartDate: _asDate(json['CycleStartDate'] ?? json['cycleStartDate']),
      cycleEndDate: _asDate(json['CycleEndDate'] ?? json['cycleEndDate']),
      totalScore: _asInt(json['TotalScore'] ?? json['totalScore']),
      totalEmployeeScore:
          _asInt(json['TotalEmployeeScore'] ?? json['totalEmployeeScore']),
      totalManagerScore:
          _asInt(json['TotalManagerScore'] ?? json['totalManagerScore']),
      feedback: (json['Feedback'] ?? json['feedback'])?.toString(),
      canEdit: json['CanEdit'] == true ||
          json['canEdit']?.toString().toLowerCase() == 'true',
      canSubmitFeedback: json['CanSubmitFeedback'] == true ||
          json['canSubmitFeedback']?.toString().toLowerCase() == 'true',
      canConfirm: json['CanConfirm'] == true ||
          json['canConfirm']?.toString().toLowerCase() == 'true',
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
