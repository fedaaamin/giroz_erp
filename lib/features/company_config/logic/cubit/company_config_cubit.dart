import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/company_config/data/models/company_configuration.dart';
import 'package:giroz_erp/features/company_config/data/repos/company_config_repository.dart';
import 'package:giroz_erp/features/company_config/logic/cubit/company_config_state.dart';

class CompanyConfigCubit extends Cubit<CompanyConfigState> {
  CompanyConfigCubit({required CompanyConfigRepository repository})
    : _repository = repository,
      super(const CompanyConfigState());

  final CompanyConfigRepository _repository;
  int _loadRequestId = 0;

  Future<void> load() async {
    final requestId = ++_loadRequestId;
    emit(state.copyWith(status: CompanyConfigStatus.loading));
    try {
      final configuration = await _repository.getCompanyConfiguration();
      if (isClosed || requestId != _loadRequestId) return;
      emit(
        CompanyConfigState(
          status: CompanyConfigStatus.success,
          configuration: configuration,
        ),
      );
    } catch (_) {
      if (isClosed || requestId != _loadRequestId) return;
      emit(
        const CompanyConfigState(
          status: CompanyConfigStatus.failure,
          configuration: CompanyConfiguration(),
        ),
      );
    }
  }

  void clear() {
    _loadRequestId++;
    emit(const CompanyConfigState());
  }
}
