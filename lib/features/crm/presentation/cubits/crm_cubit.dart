import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/crm/domain/usecases/crm_usecases.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_deleted_leads_ops.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_leads_ops.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_stage_ops.dart';
import 'package:giroz_erp/features/crm/presentation/cubits/crm_state.dart';

class CrmCubit extends Cubit<CrmState>
    with CrmLeadsOps, CrmDeletedLeadsOps, CrmStageOps {
  CrmCubit({
    required GetCrmAnalytics getCrmAnalytics,
    required GetLeads getLeads,
    required AddLead addLeadUseCase,
    required UpdateLead updateLead,
    required GetCustomers getCustomers,
    required AddCustomer addCustomer,
    required UpdateCustomer updateCustomer,
  })  : _getCrmAnalytics = getCrmAnalytics,
        _getLeads = getLeads,
        _addLeadUseCase = addLeadUseCase,
        _updateLead = updateLead,
        _getCustomers = getCustomers,
        _addCustomer = addCustomer,
        _updateCustomer = updateCustomer,
        super(const CrmState());

  final GetCrmAnalytics _getCrmAnalytics;
  final GetLeads _getLeads;
  final AddLead _addLeadUseCase;
  final UpdateLead _updateLead;
  final GetCustomers _getCustomers;
  final AddCustomer _addCustomer;
  final UpdateCustomer _updateCustomer;

  @override
  GetLeads get crmGetLeads => _getLeads;

  @override
  AddLead get crmAddLead => _addLeadUseCase;

  @override
  UpdateLead get crmUpdateLead => _updateLead;

  @override
  GetCustomers get crmGetCustomers => _getCustomers;

  @override
  AddCustomer get crmAddCustomer => _addCustomer;

  @override
  UpdateCustomer get crmUpdateCustomer => _updateCustomer;

  Future<void> load() async {
    emit(state.copyWith(status: CrmStatus.loading, clearError: true));
    try {
      final analytics = await _getCrmAnalytics();
      emit(
        state.copyWith(
          status: CrmStatus.success,
          analytics: analytics,
        ),
      );
      ensureDeletedLeadsSeeded();
    } catch (_) {
      emit(
        state.copyWith(
          status: CrmStatus.failure,
          errorMessage: 'Failed to load CRM analytics',
        ),
      );
    }
  }

  Future<void> loadLeads() async {
    if (isClosed) return;
    final requestId = ++leadsRequestId;
    emit(state.copyWith(leadsLoading: true, clearError: true));
    try {
      final leads = await _getLeads();
      if (isClosed || requestId != leadsRequestId) return;
      emit(
        state.copyWith(
          leads: List.from(leads),
          leadsLoading: false,
        ),
      );
      ensureDeletedLeadsSeeded();
    } catch (_) {
      if (isClosed || requestId != leadsRequestId) return;
      emit(
        state.copyWith(
          leadsLoading: false,
          errorMessage: 'Failed to load leads',
        ),
      );
    }
  }

  void setBottomNavIndex(int index) {
    if (index == state.bottomNavIndex) return;
    emit(state.copyWith(bottomNavIndex: index));
    if (index == 1 && state.leads.isEmpty && !state.leadsLoading) {
      loadLeads();
    }
    if (index == 2) {
      ensureDeletedLeadsSeeded();
    }
  }
}
