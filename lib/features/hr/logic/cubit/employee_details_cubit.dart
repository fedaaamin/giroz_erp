import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr/data/repos/hr_repository.dart';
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
    String? errorMessage,
    bool clearError = false,
  }) {
    return EmployeeDetailsState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, profile, errorMessage];
}

class EmployeeDetailsCubit extends Cubit<EmployeeDetailsState> {
  EmployeeDetailsCubit({required HrRepository repository})
      : _repository = repository,
        super(const EmployeeDetailsState());

  final HrRepository _repository;
  String? _employeeId;

  Future<void> load(String employeeId) async {
    _employeeId = employeeId;
    emit(
      state.copyWith(status: EmployeeDetailsStatus.loading, clearError: true),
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
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: EmployeeDetailsStatus.failure,
          errorMessage: 'Failed to load employee',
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
