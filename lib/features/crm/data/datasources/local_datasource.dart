import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/features/crm/data/models/crm_analytics_model.dart';
import 'package:giroz_erp/features/crm/domain/entities/crm_analytics.dart';
import 'package:giroz_erp/features/crm/domain/entities/customer.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage_history.dart';
import 'package:giroz_erp/features/crm/domain/entities/opportunity.dart';

class CrmLocalDataSource {
  CrmLocalDataSource() {
    _seed();
  }

  final List<Lead> _leads = [];
  final List<Customer> _customers = [];
  final List<Opportunity> _opportunities = [];

  void _seed() {
    final now = DateTime.now();
    _leads.addAll([
      Lead(
        id: 'ld1',
        name: 'Hana Mansour',
        company: 'Giroz Website',
        source: 'Organic',
        stage: LeadStage.lead,
        email: 'hana@giroz.io',
        owner: 'Admin',
        quotationNumber: 'QTN-2024-045',
        value: 6164964,
        rating: 0,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      Lead(
        id: 'ld2',
        name: 'Karim Adel',
        company: 'Tech Innovators',
        source: 'Referral',
        stage: LeadStage.lead,
        email: 'karim@tech.io',
        owner: 'Khaled',
        quotationNumber: 'QTN-2024-048',
        value: 450000,
        rating: 1,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      Lead(
        id: 'ld3',
        name: 'Maya Said',
        company: 'Zenith Corp',
        source: 'LinkedIn',
        stage: LeadStage.quotation,
        email: 'maya@zenith.com',
        owner: 'Admin',
        quotationNumber: 'QTN-2024-047',
        value: 2100000,
        rating: 3,
        createdAt: now.subtract(const Duration(days: 4)),
        stageHistory: [
          LeadStageHistoryEntry(
            id: 'sh-ld3-1',
            from: LeadStage.lead,
            to: LeadStage.quotation,
            movedBy: 'Admin',
            movedAt: now.subtract(const Duration(days: 2, hours: 3)),
          ),
        ],
      ),
      Lead(
        id: 'ld4',
        name: 'Sara Nabil',
        company: 'Stellar Systems',
        source: 'Direct',
        stage: LeadStage.quotation,
        email: 'sara@stellar.com',
        owner: 'Sarah',
        quotationNumber: 'QTN-2024-049',
        value: 125000,
        rating: 1,
        createdAt: now.subtract(const Duration(days: 5)),
        stageHistory: [
          LeadStageHistoryEntry(
            id: 'sh-ld4-1',
            from: LeadStage.lead,
            to: LeadStage.quotation,
            movedBy: 'Sarah',
            movedAt: now.subtract(const Duration(days: 3)),
          ),
        ],
      ),
      Lead(
        id: 'ld5',
        name: 'Omar Farid',
        company: 'Hamada Corp',
        source: 'Direct',
        stage: LeadStage.firstAct,
        email: 'omar@hamada.com',
        owner: 'Admin',
        quotationNumber: 'QTN-2024-046',
        value: 6840,
        rating: 2,
        quotationFrozen: true,
        createdAt: now.subtract(const Duration(days: 7)),
        stageHistory: [
          LeadStageHistoryEntry(
            id: 'sh-ld5-2',
            from: LeadStage.quotation,
            to: LeadStage.firstAct,
            movedBy: 'Admin',
            movedAt: now.subtract(const Duration(days: 1, hours: 5)),
          ),
          LeadStageHistoryEntry(
            id: 'sh-ld5-1',
            from: LeadStage.lead,
            to: LeadStage.quotation,
            movedBy: 'Admin',
            movedAt: now.subtract(const Duration(days: 5)),
          ),
        ],
      ),
      Lead(
        id: 'ld6',
        name: 'Lina Haddad',
        company: 'Blue Wave Ltd',
        source: 'Search',
        stage: LeadStage.firstAct,
        email: 'lina@bluewave.com',
        owner: 'Ahmed',
        quotationNumber: 'QTN-2024-050',
        value: 32500,
        rating: 3,
        quotationFrozen: true,
        createdAt: now.subtract(const Duration(days: 8)),
        stageHistory: [
          LeadStageHistoryEntry(
            id: 'sh-ld6-2',
            from: LeadStage.quotation,
            to: LeadStage.firstAct,
            movedBy: 'Ahmed',
            movedAt: now.subtract(const Duration(hours: 18)),
          ),
          LeadStageHistoryEntry(
            id: 'sh-ld6-1',
            from: LeadStage.lead,
            to: LeadStage.quotation,
            movedBy: 'Ahmed',
            movedAt: now.subtract(const Duration(days: 4)),
          ),
        ],
      ),
      Lead(
        id: 'ld7',
        name: 'Nour Saleh',
        company: 'Peak Performance',
        source: 'Events',
        stage: LeadStage.negotiate,
        email: 'nour@peak.com',
        owner: 'Admin',
        quotationNumber: 'QTN-2024-051',
        value: 920000,
        rating: 3,
        quotationFrozen: true,
        createdAt: now.subtract(const Duration(days: 10)),
        stageHistory: [
          LeadStageHistoryEntry(
            id: 'sh-ld7-3',
            from: LeadStage.secondAct,
            to: LeadStage.negotiate,
            movedBy: 'Admin',
            movedAt: now.subtract(const Duration(hours: 6)),
          ),
          LeadStageHistoryEntry(
            id: 'sh-ld7-2',
            from: LeadStage.firstAct,
            to: LeadStage.secondAct,
            movedBy: 'Khaled',
            movedAt: now.subtract(const Duration(days: 2)),
          ),
          LeadStageHistoryEntry(
            id: 'sh-ld7-1',
            from: LeadStage.quotation,
            to: LeadStage.firstAct,
            movedBy: 'Admin',
            movedAt: now.subtract(const Duration(days: 6)),
          ),
        ],
      ),
      Lead(
        id: 'ld8',
        name: 'Rami Zenith',
        company: 'Zenith Corp',
        source: 'Referral',
        stage: LeadStage.lead,
        email: 'rami@zenith.com',
        phone: '+20 100 222 3344',
        owner: 'Sarah',
        quotationNumber: 'QTN-2024-052',
        value: 380000,
        rating: 2,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      Lead(
        id: 'ld9',
        name: 'Huda Peak',
        company: 'Peak Performance',
        source: 'Direct',
        stage: LeadStage.quotation,
        email: 'huda@peak.com',
        owner: 'Ahmed',
        quotationNumber: 'QTN-2024-053',
        value: 210000,
        rating: 1,
        createdAt: now.subtract(const Duration(days: 3)),
        stageHistory: [
          LeadStageHistoryEntry(
            id: 'sh-ld9-1',
            from: LeadStage.lead,
            to: LeadStage.quotation,
            movedBy: 'Ahmed',
            movedAt: now.subtract(const Duration(days: 1, hours: 2)),
          ),
        ],
      ),
      Lead(
        id: 'ld10',
        name: 'Youssef Peak',
        company: 'Peak Performance',
        source: 'Events',
        stage: LeadStage.closedWon,
        email: 'youssef@peak.com',
        phone: '+20 111 555 6677',
        owner: 'Admin',
        quotationNumber: 'QTN-2024-040',
        value: 540000,
        rating: 3,
        quotationFrozen: true,
        closeDate: now.subtract(const Duration(days: 2)),
        feedbackNotes: 'Deal closed after final negotiation on seats.',
        createdAt: now.subtract(const Duration(days: 20)),
        stageHistory: [
          LeadStageHistoryEntry(
            id: 'sh-ld10-3',
            from: LeadStage.negotiate,
            to: LeadStage.closedWon,
            movedBy: 'Admin',
            movedAt: now.subtract(const Duration(days: 2)),
          ),
          LeadStageHistoryEntry(
            id: 'sh-ld10-2',
            from: LeadStage.firstAct,
            to: LeadStage.negotiate,
            movedBy: 'Admin',
            movedAt: now.subtract(const Duration(days: 8)),
          ),
          LeadStageHistoryEntry(
            id: 'sh-ld10-1',
            from: LeadStage.lead,
            to: LeadStage.firstAct,
            movedBy: 'Ahmed',
            movedAt: now.subtract(const Duration(days: 15)),
          ),
        ],
      ),
    ]);

    _customers.addAll([
      const Customer(
        id: 'c1',
        name: 'Al Noor Trading',
        industry: 'Wholesale',
        email: 'ops@alnoor.com',
        phone: '+971500000001',
        status: 'Active',
        lifetimeValue: 128000,
      ),
      const Customer(
        id: 'c2',
        name: 'Gulf Tech LLC',
        industry: 'Technology',
        email: 'hello@gulftech.ae',
        phone: '+971500000002',
        status: 'Active',
        lifetimeValue: 245000,
      ),
      const Customer(
        id: 'c3',
        name: 'Horizon Retail',
        industry: 'Retail',
        email: 'buy@horizon.retail',
        phone: '+971500000003',
        status: 'Inactive',
        lifetimeValue: 54000,
      ),
    ]);

    _opportunities.addAll([
      Opportunity(
        id: 'op1',
        title: 'ERP Suite License',
        customerName: 'Gulf Tech LLC',
        amount: 85000,
        stage: 'Proposal',
        status: 'Open',
        closeDate: now.add(const Duration(days: 20)),
      ),
      Opportunity(
        id: 'op2',
        title: 'Warehouse Expansion Deal',
        customerName: 'Al Noor Trading',
        amount: 42000,
        stage: 'Negotiation',
        status: 'Open',
        closeDate: now.add(const Duration(days: 12)),
      ),
      Opportunity(
        id: 'op3',
        title: 'POS Rollout',
        customerName: 'Horizon Retail',
        amount: 18000,
        stage: 'Closed',
        status: 'Won',
        closeDate: now.subtract(const Duration(days: 15)),
      ),
      Opportunity(
        id: 'op4',
        title: 'Support Renewal',
        customerName: 'Cedar Foods',
        amount: 9600,
        stage: 'Closed',
        status: 'Lost',
        closeDate: now.subtract(const Duration(days: 8)),
      ),
    ]);
  }

  Future<void> _delay() => Future<void>.delayed(AppConstants.mockLatency);

  Future<List<Lead>> getLeads() async {
    await _delay();
    return List<Lead>.unmodifiable(_leads);
  }

  Future<Lead> addLead(Lead lead) async {
    await _delay();
    _leads.insert(0, lead);
    return lead;
  }

  Future<Lead> updateLead(Lead lead) async {
    await _delay();
    final index = _leads.indexWhere((e) => e.id == lead.id);
    if (index >= 0) {
      _leads[index] = lead;
    }
    return lead;
  }

  Future<List<Customer>> getCustomers() async {
    await _delay();
    return List<Customer>.unmodifiable(_customers);
  }

  Future<Customer> addCustomer(Customer customer) async {
    await _delay();
    _customers.insert(0, customer);
    return customer;
  }

  Future<Customer> updateCustomer(Customer customer) async {
    await _delay();
    final index = _customers.indexWhere((e) => e.id == customer.id);
    if (index >= 0) {
      _customers[index] = customer;
    }
    return customer;
  }

  Future<List<Opportunity>> getOpportunities() async {
    await _delay();
    return List<Opportunity>.unmodifiable(_opportunities);
  }

  Future<Opportunity> addOpportunity(Opportunity opportunity) async {
    await _delay();
    _opportunities.insert(0, opportunity);
    return opportunity;
  }

  Future<Opportunity> updateOpportunity(Opportunity opportunity) async {
    await _delay();
    final index = _opportunities.indexWhere((e) => e.id == opportunity.id);
    if (index >= 0) {
      _opportunities[index] = opportunity;
    }
    return opportunity;
  }

  Future<CrmAnalytics> getAnalytics() async {
    await _delay();
    return CrmAnalyticsModel.mock();
  }
}
