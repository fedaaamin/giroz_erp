import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/networking/api_envelope.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/core/networking/api_response.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/dashboard_crm/crm_analytics.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_leadFilter_lookups.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/CrmLookupModel.dart';
import 'package:giroz_erp/features/crm/data/models/deleted_lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_filter/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_move_comment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_write_request.dart';

class CrmRepository {
  CrmRepository(this._client);

  final ApiClient _client;

  Future<CrmAnalytics> getAnalytics() async {
    final raw = await _read(
      ApiConfig.leadDashboardAll,
      emptyMessage: 'Empty CRM dashboard response',
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty CRM dashboard response');
    }
    return CrmAnalytics.fromJson(Map<String, dynamic>.from(raw));
  }

  /// Cards arrive as JSON arrays separated by newlines. Join them into one list.
  Future<List<LeadCard>> getLeads([
    LeadAdvancedFilters filters = LeadAdvancedFilters.empty,
  ]) async {
    final res = await _client.get<String>(
      ApiConfig.leadsCards,
      queryParameters: filters.toQuery(),
      options: Options(responseType: ResponseType.plain),
    );
    final body = res.data?.trim() ?? '';
    if (body.isEmpty) {
      throw const ApiException(message: 'Empty CRM cards response');
    }
    final leads = <LeadCard>[];
    for (final line in body.split('\n')) {
      final text = line.trim();
      if (text.isEmpty) continue;
      final decoded = jsonDecode(text);
      if (decoded is! List) {
        throw const ApiException(message: 'Empty CRM cards response');
      }
      for (final item in decoded) {
        if (item is! Map) continue;
        leads.add(LeadCard.fromJson(Map<String, dynamic>.from(item)));
      }
    }
    return leads;
  }

  Future<void> addLead(LeadWriteRequest request) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.leads,
      data: request.toCreateJson(),
    );
    _throwIfFailed(res.data);
  }

  Future<void> updateLead(LeadWriteRequest request) async {
    final res = await _client.put<Map<String, dynamic>>(
      ApiConfig.leadById(request.id),
      data: request.toUpdateJson(),
    );
    _throwIfFailed(res.data);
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

  Future<void> moveLeadStatus({
    required String leadId,
    required String pipelineStatus,
    int customerRating = 0,
    bool confirmQuotation = false,
  }) async {
    final res = await _client.patch<Map<String, dynamic>>(
      ApiConfig.leadStatus(leadId),
      data: {
        'PipelineStatus': pipelineStatus,
        'CustomerRating': customerRating,
        'ConfirmQuotation': confirmQuotation,
      },
    );
    _throwIfFailed(res.data);
  }

  Future<CrmLeadFilterLookups> getLeadLookups() async {
    final raw = await _read(
      ApiConfig.leadsLookupForForm,
      emptyMessage: 'Empty CRM lookup response',
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty CRM lookup response');
    }
    return CrmLeadFilterLookups.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<
    ({List<CrmCampaignLookup> campaigns, List<CrmLookupModel> outsideChannels})
  >
  getCampaignLookups() async {
    final raw = await _read(
      ApiConfig.leadsLookupForForm2,
      emptyMessage: 'Empty CRM campaign lookup response',
    );
    if (raw is! Map) {
      throw const ApiException(message: 'Empty CRM campaign lookup response');
    }
    final json = Map<String, dynamic>.from(raw);
    return (
      campaigns: CrmCampaignLookup.listFromData(json),
      outsideChannels: [
        for (final row in jsonMaps(jsonAt(json, 'ChannelsLookup')))
          CrmLookupModel.fromJson(row),
      ],
    );
  }

  Future<List<CrmLookupModel>> getDeleteReasons() async {
    final raw = await _read(
      ApiConfig.leadsDeletedReasons,
      emptyMessage: 'Empty CRM delete-reasons response',
    );
    return [
      for (final item in jsonMaps(raw)) CrmLookupModel.fromDeleteReason(item),
    ];
  }

  Future<List<DeletedLead>> getDeletedLeads({String criteria = ''}) async {
    final raw = await _read(
      ApiConfig.leadsDeleted,
      query: {
        'page': 1,
        'size': 20,
        if (criteria.trim().isNotEmpty) 'criteria': criteria.trim(),
      },
      emptyMessage: 'Empty CRM deleted-leads response',
    );
    return [for (final item in jsonMaps(raw)) DeletedLead.fromJson(item)];
  }

  Future<LeadDetails> getLeadHistory({
    required String leadId,
    required String customerId,
    required String statusId,
    required bool isClosed,
  }) async {
    final queryCustomerId = isClosed && customerId.trim().isNotEmpty
        ? customerId
        : leadId;
    final raw = await _read(
      ApiConfig.leadsHistory,
      query: {
        'customerId': queryCustomerId,
        if (statusId.trim().isNotEmpty) 'statusId': statusId,
      },
      emptyMessage: 'Empty CRM history response',
    );
    final data = jsonMap(raw);
    if (data == null) {
      throw const ApiException(message: 'Empty CRM history response');
    }
    return LeadDetails.fromJson(data);
  }

  Future<List<LeadMoveComment>> getLeadComments(String targetId) async {
    if (targetId.trim().isEmpty) return const [];
    final raw = await _read(
      ApiConfig.leadComments(targetId),
      emptyMessage: 'Empty CRM comments response',
    );
    return [for (final item in jsonMaps(raw)) LeadMoveComment.fromJson(item)];
  }

  Future<void> addMoveComment({
    required String historyLineId,
    required String comment,
  }) async {
    final res = await _client.post<Map<String, dynamic>>(
      ApiConfig.leadHistoryComment(historyLineId),
      data: {'Comment': comment},
    );
    _throwIfFailed(res.data);
  }

  Future<void> updateLeadComment({
    required String commentId,
    required String commentText,
  }) async {
    final res = await _client.put<Map<String, dynamic>>(
      ApiConfig.leadComments(commentId),
      data: {'Comment': commentText},
    );
    _throwIfFailed(res.data);
  }

  Future<void> deleteLeadComment(String commentId) async {
    final res = await _client.delete<Map<String, dynamic>>(
      ApiConfig.leadComments(commentId),
    );
    _throwIfFailed(res.data);
  }

  Future<Object?> _read(
    String path, {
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
    return ApiEnvelope.payload(envelope);
  }

  void _throwIfFailed(Object? body) {
    if (body is! Map) return;
    final parsed = ApiResponse.fromJson(Map<String, dynamic>.from(body), (_) {
      return true;
    });
    if (!parsed.success) {
      throw ApiException(message: parsed.message, errors: parsed.errors);
    }
  }
}
