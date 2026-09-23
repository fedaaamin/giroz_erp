import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/api_response.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/lead_card_models.dart';
import 'package:giroz_erp/features/crm/data/models/lead_dashboard_models.dart';
import 'package:giroz_erp/features/crm/data/models/lead_history_models.dart';
import 'package:giroz_erp/features/crm/data/models/lead_lookup_models.dart';
import 'package:giroz_erp/features/crm/data/models/lead_write_models.dart';
import 'package:giroz_erp/features/crm/data/models/lead_advanced_filters.dart';

class CrmRemoteDataSource {
  CrmRemoteDataSource(this._client);

  final ApiClient _client;

  /// One call: `GET /api/lead-dashboard/all`.
  Future<LeadDashboardDto> fetchDashboard() {
    return _get(
      ApiConfig.leadDashboardAll,
      _parseDashboard,
      emptyMessage: 'Empty CRM dashboard response',
    );
  }

  Future<List<LeadCardDto>> fetchCards(LeadAdvancedFilters filters) {
    return _get(
      ApiConfig.leadsCards,
      (raw) => [for (final item in jsonMaps(raw)) LeadCardDto.fromJson(item)],
      query: filters.toQuery(),
      emptyMessage: 'Empty CRM cards response',
    );
  }

  Future<LeadLookupFormDto> fetchLookups() {
    return _get(
      ApiConfig.leadsLookupForForm,
      _parseLookupForm,
      emptyMessage: 'Empty CRM lookup response',
    );
  }

  Future<LeadLookupForm2Dto> fetchLookupForForm2() {
    return _get(
      ApiConfig.leadsLookupForForm2,
      _parseLookupForm2,
      emptyMessage: 'Empty CRM campaign lookup response',
    );
  }

  Future<List<DeleteReasonDto>> fetchDeleteReasons() {
    return _get(
      ApiConfig.leadsDeletedReasons,
      (raw) => [for (final item in jsonMaps(raw)) DeleteReasonDto.fromJson(item)],
      emptyMessage: 'Empty CRM delete-reasons response',
    );
  }

  Future<LeadCardDto?> createLead(LeadCreateBody body) {
    return _write(
      () => _client.post<Map<String, dynamic>>(
        ApiConfig.leads,
        data: body.toJson(),
      ),
    );
  }

  Future<LeadCardDto?> updateLead(String id, LeadUpdateBody body) {
    return _write(
      () => _client.put<Map<String, dynamic>>(
        ApiConfig.leadById(id),
        data: body.toJson(),
      ),
    );
  }

  Future<void> deleteLead({
    required String id,
    int? deleteLeadReasonId,
    String? deleteDescription,
  }) async {
    final res = await _client.delete<Map<String, dynamic>>(
      ApiConfig.leadById(id),
      queryParameters: {
        'deleteLeadReasonId': ?deleteLeadReasonId,
        if (deleteDescription != null && deleteDescription.isNotEmpty)
          'deleteDescription': deleteDescription,
      },
    );
    _throwIfFailed(res.data);
  }

  Future<void> patchStatus(String id, LeadStatusBody body) {
    return _writeNullable(
      () => _client.patch<Map<String, dynamic>>(
        ApiConfig.leadStatus(id),
        data: body.toJson(),
      ),
    );
  }

  Future<List<DeletedLeadDto>> fetchDeleted({
    String criteria = '',
    int page = 1,
    int size = 20,
  }) {
    return _get(
      ApiConfig.leadsDeleted,
      (raw) => [for (final item in jsonMaps(raw)) DeletedLeadDto.fromJson(item)],
      query: {
        'page': page,
        'size': size,
        if (criteria.trim().isNotEmpty) 'criteria': criteria.trim(),
      },
      emptyMessage: 'Empty CRM deleted-leads response',
    );
  }

  Future<List<LeadHistoryRowDto>> fetchHistory({
    required String customerId,
    String? statusId,
  }) {
    return _get(
      ApiConfig.leadsHistory,
      (raw) => [
        for (final item in jsonMaps(raw)) LeadHistoryRowDto.fromJson(item),
      ],
      query: {
        'customerId': customerId,
        if (statusId != null && statusId.isNotEmpty) 'statusId': statusId,
      },
      emptyMessage: 'Empty CRM history response',
    );
  }

  Future<List<LeadCommentDto>> fetchComments(String historyLineId) {
    return _get(
      ApiConfig.leadComments(historyLineId),
      (raw) => [for (final item in jsonMaps(raw)) LeadCommentDto.fromJson(item)],
      emptyMessage: 'Empty CRM comments response',
    );
  }

  Future<void> addComment({
    required String historyId,
    required String comment,
  }) {
    return _writeNullable(
      () => _client.post<Map<String, dynamic>>(
        ApiConfig.leadHistoryComment(historyId),
        data: {'Comment': comment},
      ),
    );
  }

  Future<T> _get<T>(
    String path,
    T? Function(Object? raw) parse, {
    Map<String, dynamic>? query,
    required String emptyMessage,
  }) async {
    final res = await _client.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
    );
    final body = res.data;
    if (body == null) throw ApiException(message: emptyMessage);

    final envelope = ApiEnvelope.unwrapResultWhenDataMissing(body);
    if (!ApiEnvelope.isSuccess(envelope)) {
      throw ApiException(
        message: ApiEnvelope.messageOf(envelope, emptyMessage),
      );
    }

    final parsed = parse(ApiEnvelope.payload(envelope));
    if (parsed == null) throw ApiException(message: emptyMessage);
    return parsed;
  }

  LeadDashboardDto? _parseDashboard(Object? raw) {
    if (raw is! Map) return null;
    return LeadDashboardDto.fromJson(Map<String, dynamic>.from(raw));
  }

  LeadLookupFormDto? _parseLookupForm(Object? raw) {
    if (raw is! Map) return null;
    return LeadLookupFormDto.fromJson(Map<String, dynamic>.from(raw));
  }

  LeadLookupForm2Dto? _parseLookupForm2(Object? raw) {
    if (raw is! Map) return null;
    return LeadLookupForm2Dto.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<LeadCardDto?> _write(Future<dynamic> Function() call) async {
    final res = await call();
    final body = res.data;
    if (body is! Map) return null;
    final parsed = ApiResponse.fromJson(
      Map<String, dynamic>.from(body),
      (raw) {
        if (raw is! Map) return null;
        return LeadCardDto.fromJson(Map<String, dynamic>.from(raw));
      },
    );
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
    return parsed.data;
  }

  Future<void> _writeNullable(Future<dynamic> Function() call) async {
    final res = await call();
    _throwIfFailed(res.data);
  }

  void _throwIfFailed(Object? body) {
    if (body is! Map) return;
    final parsed = ApiResponse.fromJson(
      Map<String, dynamic>.from(body),
      (_) => true,
    );
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
  }
}
