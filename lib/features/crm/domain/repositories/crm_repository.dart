import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/crm/domain/entities/customer.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/opportunity.dart';

abstract class CrmRepository {
  Future<CrmAnalytics> getAnalytics();

  Future<List<Lead>> getLeads();
  Future<Lead> addLead(Lead lead);
  Future<Lead> updateLead(Lead lead);

  Future<List<Customer>> getCustomers();
  Future<Customer> addCustomer(Customer customer);
  Future<Customer> updateCustomer(Customer customer);

  Future<List<Opportunity>> getOpportunities();
  Future<Opportunity> addOpportunity(Opportunity opportunity);
  Future<Opportunity> updateOpportunity(Opportunity opportunity);
}
