import 'package:giroz_erp/features/crm/data/datasources/crm_remote_datasource.dart';
import 'package:giroz_erp/features/crm/data/models/lead_write_models.dart';
import 'package:giroz_erp/features/crm/data/models/crm_analytics.dart';
import 'package:giroz_erp/features/crm/data/models/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/crm_lead_lookups.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';
import 'package:giroz_erp/features/crm/data/models/customer.dart';
import 'package:giroz_erp/features/crm/data/models/deleted_lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_attachment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage_history.dart';
import 'package:giroz_erp/features/crm/data/models/opportunity.dart';
import 'package:giroz_erp/features/crm/data/repos/crm_repository.dart';

class CrmRepositoryImpl implements CrmRepository {
  CrmRepositoryImpl(this._remote);

  final CrmRemoteDataSource _remote;

  @override
  Future<CrmAnalytics> getAnalytics() async {
    final dto = await _remote.fetchDashboard();
    return dto.toEntity();
  }

  @override
  Future<List<Lead>> getLeads([
    LeadAdvancedFilters filters = LeadAdvancedFilters.empty,
  ]) async {
    final cards = await _remote.fetchCards(filters);
    return [for (final card in cards) card.toEntity()];
  }

  @override
  Future<Lead> addLead(Lead lead) async {
    final dto = await _remote.createLead(LeadCreateBody(lead));
    return dto?.toEntity() ?? lead;
  }

  @override
  Future<Lead> updateLead(Lead lead) async {
    final dto = await _remote.updateLead(lead.id, LeadUpdateBody(lead));
    return dto?.toEntity() ?? lead;
  }

  @override
  Future<void> deleteLead({
    required String id,
    int? deleteLeadReasonId,
    String? deleteDescription,
  }) {
    return _remote.deleteLead(
      id: id,
      deleteLeadReasonId: deleteLeadReasonId,
      deleteDescription: deleteDescription,
    );
  }

  @override
  Future<void> moveLeadStatus({
    required String leadId,
    required String pipelineStatus,
    int customerRating = 0,
    bool confirmQuotation = false,
  }) {
    return _remote.patchStatus(
      leadId,
      LeadStatusBody(
        pipelineStatus: pipelineStatus,
        customerRating: customerRating,
        confirmQuotation: confirmQuotation,
      ),
    );
  }

  @override
  Future<CrmLeadLookups> getLeadLookups() async {
    final form = await _remote.fetchLookups();
    return form.toEntity();
  }

  @override
  Future<List<CrmCampaignLookup>> getCampaignLookups() async {
    final dto = await _remote.fetchLookupForForm2();
    return dto.toEntity();
  }

  @override
  Future<List<CrmNamedOption>> getDeleteReasons() async {
    final rows = await _remote.fetchDeleteReasons();
    return [for (final row in rows) row.toEntity()];
  }

  @override
  Future<List<DeletedLead>> getDeletedLeads({String criteria = ''}) async {
    final rows = await _remote.fetchDeleted(criteria: criteria);
    return [
      for (final row in rows)
        DeletedLead(
          id: row.card.id,
          name: row.card.title,
          company: row.card.customerName.isEmpty
              ? row.card.companyName
              : row.card.customerName,
          code: row.card.number,
          deletionReason: row.deleteReason.isEmpty
              ? row.deleteDescription
              : row.deleteReason,
          deletedAt: row.deletedAt ?? DateTime.now(),
          assignedTo: row.card.assignedUserName,
          value: row.card.amountTargeted,
          phone: row.card.companyPhone,
          source: row.card.campaignTitle,
        ),
    ];
  }

  @override
  Future<List<LeadStageHistoryEntry>> getLeadHistory(Lead lead) async {
    final id = lead.stage.isClosed && lead.customerId.isNotEmpty
        ? lead.customerId
        : lead.id;
    final rows = await _remote.fetchHistory(
      customerId: id,
      statusId: lead.pipelineStatusId,
    );
    return [for (final row in rows) row.toEntity()];
  }

  @override
  Future<LeadStageHistoryEntry> getMoveComments(
    LeadStageHistoryEntry move,
  ) async {
    final comments = await _remote.fetchComments(move.historyLineId);
    final notes = <String>[
      ...move.notes,
      for (final comment in comments)
        if (comment.commentText.isNotEmpty) comment.commentText,
    ];
    final files = <LeadAttachment>[
      for (final comment in comments)
        for (final file in comment.attachments) file.toEntity(),
    ];
    return move.copyWith(notes: notes, files: files);
  }

  @override
  Future<void> addMoveComment({
    required String historyLineId,
    required String comment,
  }) {
    return _remote.addComment(historyId: historyLineId, comment: comment);
  }

  @override
  Future<List<Customer>> getCustomers() async => const [];

  @override
  Future<Customer> addCustomer(Customer customer) async => customer;

  @override
  Future<Customer> updateCustomer(Customer customer) async => customer;

  @override
  Future<List<Opportunity>> getOpportunities() async => const [];

  @override
  Future<Opportunity> addOpportunity(Opportunity opportunity) async =>
      opportunity;

  @override
  Future<Opportunity> updateOpportunity(Opportunity opportunity) async =>
      opportunity;
}
