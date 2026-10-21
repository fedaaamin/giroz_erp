import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_cubit.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_leadFilter_lookups.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';
import 'package:giroz_erp/features/crm/data/models/lead_filter/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_customer_key.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_move_comment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_stage_timeLine.dart';
import 'package:giroz_erp/features/crm/data/models/lead_write_request.dart';
import 'package:giroz_erp/features/crm/data/repos/crm_repository.dart';
import 'package:giroz_erp/features/crm/logic/crm_lead_helpers.dart';
import 'package:giroz_erp/features/crm/logic/lead_history_mapping.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_state.dart';

part 'crm_cubit_lookups.dart';
part 'crm_cubit_leads.dart';
part 'crm_cubit_details.dart';
part 'crm_cubit_deleted.dart';
part 'crm_cubit_stage.dart';

/// CRM facade. Feature methods live in `part` mixins below.
class CrmCubit extends Cubit<CrmState>
    with
        CrmCubitLookups,
        CrmCubitLeads,
        CrmCubitDetails,
        CrmCubitDeleted,
        CrmCubitStage {
  CrmCubit({required CrmRepository repository})
    : _repository = repository,
      super(const CrmState());

  @override
  final CrmRepository _repository;

  /// Drops a stale cards response if a newer `loadLeads` already started.
  @override
  int _leadsRequestId = 0;

  @override
  bool _form2LookupsLoaded = false;

  Future<void> load() async {
    emit(state.copyWith(status: CrmStatus.loading, clearError: true));
    try {
      final analytics = await _repository.getAnalytics();
      emit(state.copyWith(status: CrmStatus.success, analytics: analytics));
    } catch (e) {
      emit(
        state.copyWith(
          status: CrmStatus.failure,
          errorMessage: _errorText(e, 'Failed to load CRM analytics'),
        ),
      );
    }
  }

  void setBottomNavIndex(int index) {
    if (index == state.bottomNavIndex) return;
    emit(
      state.copyWith(
        bottomNavIndex: index,
        leadsLoading: _loadingLeadsTab(index),
        deletedLeadsLoading: _loadingDeletedTab(index),
      ),
    );
    if (index == 1) openLeadsBoard();
    if (index == 2) openDeletedLeads();
  }

  bool? _loadingLeadsTab(int index) {
    if (index != 1 || state.leads.isNotEmpty) return null;
    return true;
  }

  bool? _loadingDeletedTab(int index) {
    if (index != 2 || state.deletedLeads.isNotEmpty) return null;
    return true;
  }

  @override
  String _errorText(Object error, String fallback) {
    final text = error.toString().trim();
    return text.isEmpty ? fallback : error.toString();
  }
}
