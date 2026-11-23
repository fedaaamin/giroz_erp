import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/optional.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_employees_repository.dart';
import 'package:giroz_erp/features/profile/data/models/user_profile.dart';

enum EmployeeDetailsStatus { initial, loading, ready, failure }

class EmployeeDetailsState extends Equatable {
  const EmployeeDetailsState({
    this.status = EmployeeDetailsStatus.initial,
    this.profile,
    this.errorMessage,
  });

  final EmployeeDetailsStatus status;
  final UserProfile? profile;
  final String? errorMessage;

  bool get isLoading => status == EmployeeDetailsStatus.loading;
  bool get hasError => status == EmployeeDetailsStatus.failure;

  EmployeeDetailsState copyWith({
    EmployeeDetailsStatus? status,
    UserProfile? profile,
    Optional<String>? errorMessage,
  }) {
    return EmployeeDetailsState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, profile, errorMessage];
}

class EmployeeDetailsCubit extends Cubit<EmployeeDetailsState> {
  EmployeeDetailsCubit({required HrEmployeesRepository repository})
    : _repository = repository,
      super(const EmployeeDetailsState());

  final HrEmployeesRepository _repository;
  String? _employeeId;

  Future<void> load(String employeeId) async {
    _employeeId = employeeId;
    emit(
      state.copyWith(
        status: EmployeeDetailsStatus.loading,
        errorMessage: const Optional(null),
      ),
    );
    try {
      final profile = await _repository.getTeamEmployeeProfile(employeeId);
      if (isClosed) return;
      emit(
        state.copyWith(status: EmployeeDetailsStatus.ready, profile: profile),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDetailsStatus.failure,
          errorMessage: Optional(e.message),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDetailsStatus.failure,
          errorMessage: const Optional('Failed to load employee'),
        ),
      );
    }
  }

  Future<void> reload() async {
    final employeeId = _employeeId;
    if (employeeId == null) return;
    await load(employeeId);
  }
}
