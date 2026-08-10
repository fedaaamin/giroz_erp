import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/crm/domain/entities/customer.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/opportunity.dart';
import 'package:giroz_erp/features/crm/domain/repositories/crm_repository.dart';

class GetCrmAnalytics {
  const GetCrmAnalytics(this._repository);
  final CrmRepository _repository;
  Future<CrmAnalytics> call() => _repository.getAnalytics();
}

class GetLeads {
  const GetLeads(this._repository);
  final CrmRepository _repository;
  Future<List<Lead>> call() => _repository.getLeads();
}

class AddLead {
  const AddLead(this._repository);
  final CrmRepository _repository;
  Future<Lead> call(Lead lead) => _repository.addLead(lead);
}

class UpdateLead {
  const UpdateLead(this._repository);
  final CrmRepository _repository;
  Future<Lead> call(Lead lead) => _repository.updateLead(lead);
}

class GetCustomers {
  const GetCustomers(this._repository);
  final CrmRepository _repository;
  Future<List<Customer>> call() => _repository.getCustomers();
}

class AddCustomer {
  const AddCustomer(this._repository);
  final CrmRepository _repository;
  Future<Customer> call(Customer customer) =>
      _repository.addCustomer(customer);
}

class UpdateCustomer {
  const UpdateCustomer(this._repository);
  final CrmRepository _repository;
  Future<Customer> call(Customer customer) =>
      _repository.updateCustomer(customer);
}

class GetOpportunities {
  const GetOpportunities(this._repository);
  final CrmRepository _repository;
  Future<List<Opportunity>> call() => _repository.getOpportunities();
}

class AddOpportunity {
  const AddOpportunity(this._repository);
  final CrmRepository _repository;
  Future<Opportunity> call(Opportunity opportunity) =>
      _repository.addOpportunity(opportunity);
}

class UpdateOpportunity {
  const UpdateOpportunity(this._repository);
  final CrmRepository _repository;
  Future<Opportunity> call(Opportunity opportunity) =>
      _repository.updateOpportunity(opportunity);
}
