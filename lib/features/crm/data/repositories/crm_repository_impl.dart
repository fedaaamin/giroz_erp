import 'package:giroz_erp/features/crm/data/datasources/local_datasource.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/crm/domain/entities/customer.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/opportunity.dart';
import 'package:giroz_erp/features/crm/domain/repositories/crm_repository.dart';

class CrmRepositoryImpl implements CrmRepository {
  CrmRepositoryImpl(this._local);

  final CrmLocalDataSource _local;

  @override
  Future<CrmAnalytics> getAnalytics() => _local.getAnalytics();

  @override
  Future<List<Lead>> getLeads() => _local.getLeads();

  @override
  Future<Lead> addLead(Lead lead) => _local.addLead(lead);

  @override
  Future<Lead> updateLead(Lead lead) => _local.updateLead(lead);

  @override
  Future<List<Customer>> getCustomers() => _local.getCustomers();

  @override
  Future<Customer> addCustomer(Customer customer) =>
      _local.addCustomer(customer);

  @override
  Future<Customer> updateCustomer(Customer customer) =>
      _local.updateCustomer(customer);

  @override
  Future<List<Opportunity>> getOpportunities() => _local.getOpportunities();

  @override
  Future<Opportunity> addOpportunity(Opportunity opportunity) =>
      _local.addOpportunity(opportunity);

  @override
  Future<Opportunity> updateOpportunity(Opportunity opportunity) =>
      _local.updateOpportunity(opportunity);
}
