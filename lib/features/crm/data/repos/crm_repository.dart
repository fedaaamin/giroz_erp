import 'package:giroz_erp/features/crm/data/models/crm_analytics.dart';
import 'package:giroz_erp/features/crm/data/models/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/crm_lead_lookups.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';
import 'package:giroz_erp/features/crm/data/models/customer.dart';
import 'package:giroz_erp/features/crm/data/models/deleted_lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage_history.dart';
import 'package:giroz_erp/features/crm/data/models/opportunity.dart';

abstract class CrmRepository {
  Future<CrmAnalytics> getAnalytics();

  Future<List<Lead>> getLeads([
    LeadAdvancedFilters filters = LeadAdvancedFilters.empty,
  ]);
  Future<Lead> addLead(Lead lead);
  Future<Lead> updateLead(Lead lead);
  Future<void> deleteLead({
    required String id,
    int? deleteLeadReasonId,
    String? deleteDescription,
  });
  Future<void> moveLeadStatus({
    required String leadId,
    required String pipelineStatus,
    int customerRating,
    bool confirmQuotation,
  });

  Future<CrmLeadLookups> getLeadLookups();
  Future<List<CrmCampaignLookup>> getCampaignLookups();
  Future<List<CrmNamedOption>> getDeleteReasons();
  Future<List<DeletedLead>> getDeletedLeads({String criteria = ''});
  Future<List<LeadStageHistoryEntry>> getLeadHistory(Lead lead);
  Future<LeadStageHistoryEntry> getMoveComments(LeadStageHistoryEntry move);
  Future<void> addMoveComment({
    required String historyLineId,
    required String comment,
  });

  Future<List<Customer>> getCustomers();
  Future<Customer> addCustomer(Customer customer);
  Future<Customer> updateCustomer(Customer customer);

  Future<List<Opportunity>> getOpportunities();
  Future<Opportunity> addOpportunity(Opportunity opportunity);
  Future<Opportunity> updateOpportunity(Opportunity opportunity);
}
