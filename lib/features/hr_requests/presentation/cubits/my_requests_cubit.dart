import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/network/api_exception.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/domain/entities/request_status_option.dart';
import 'package:giroz_erp/features/hr_requests/domain/usecases/hr_requests_usecases.dart';
import 'package:giroz_erp/features/hr_requests/presentation/cubits/my_requests_state.dart';

class MyRequestsCubit extends Cubit<MyRequestsState> {
  MyRequestsCubit({
    required GetMyRequests getMyRequests,
    required GetRequestById getRequestById,
    required GetRequestTypes getRequestTypes,
    required CreateEmployeeRequest createEmployeeRequest,
    required UpdateEmployeeRequest updateEmployeeRequest,
    required CancelEmployeeRequest cancelEmployeeRequest,
  })  : _getMyRequests = getMyRequests,
        _getRequestById = getRequestById,
        _getRequestTypes = getRequestTypes,
        _createEmployeeRequest = createEmployeeRequest,
        _updateEmployeeRequest = updateEmployeeRequest,
        _cancelEmployeeRequest = cancelEmployeeRequest,
        super(const MyRequestsState());

  final GetMyRequests _getMyRequests;
  final GetRequestById _getRequestById;
  final GetRequestTypes _getRequestTypes;
  final CreateEmployeeRequest _createEmployeeRequest;
  final UpdateEmployeeRequest _updateEmployeeRequest;
  final CancelEmployeeRequest _cancelEmployeeRequest;

  static const _defaultStatuses = <RequestStatusOption>[
    RequestStatusOption(id: 1, name: 'Pending'),
    RequestStatusOption(id: 2, name: 'Approved'),
    RequestStatusOption(id: 3, name: 'Rejected'),
    RequestStatusOption(id: 4, name: 'Cancelled'),
    RequestStatusOption(id: 5, name: 'Pending HR Approve'),
  ];

  Future<void> bootstrap() async {
    emit(state.copyWith(status: MyRequestsStatus.loading, clearError: true));
    await loadRequestTypes();
    await load();
  }

  Future<void> loadRequestTypes() async {
    try {
      final types = await _getRequestTypes();
      emit(
        state.copyWith(
          requestTypes: types,
          statusOptions: state.statusOptions.isEmpty
              ? _defaultStatuses
              : state.statusOptions,
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          requestTypes: const [],
          errorMessage: e.message,
          statusOptions: state.statusOptions.isEmpty
              ? _defaultStatuses
              : state.statusOptions,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          requestTypes: const [],
          errorMessage: 'Failed to load request types: $e',
          statusOptions: state.statusOptions.isEmpty
              ? _defaultStatuses
              : state.statusOptions,
        ),
      );
    }
  }

  Future<void> toggleFilters() async {
    final opening = !state.filtersOpen;
    emit(state.copyWith(filtersOpen: opening));
    if (opening) {
      await loadRequestTypes();
    }
  }

  Future<void> load() async {
    emit(
      state.copyWith(
        status: MyRequestsStatus.loading,
        clearError: true,
      ),
    );
    try {
      final page = await _getMyRequests(
        pageNumber: 1,
        pageSize: 100,
        requestType: state.filterRequestTypeId,
        status: state.filterStatusId,
        fromDate: state.fromDate,
      );

      final byId = <int, RequestStatusOption>{
        for (final s in state.statusOptions.isEmpty
            ? _defaultStatuses
            : state.statusOptions)
          s.id: s,
      };
      for (final item in page.items) {
        final id = item.status;
        final name = (item.statusName ?? '').trim();
        if (id != null && name.isNotEmpty) {
          byId[id] = RequestStatusOption(id: id, name: name);
        }
      }

      emit(
        state.copyWith(
          status: MyRequestsStatus.ready,
          apiItems: page.items,
          statusOptions: byId.values.toList()
            ..sort((a, b) => a.id.compareTo(b.id)),
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: MyRequestsStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: MyRequestsStatus.failure,
          errorMessage: 'Failed to load requests',
        ),
      );
    }
  }

  void setQuery(String query) {
    emit(state.copyWith(query: query));
  }

  Future<void> applyFilters({
    DateTime? fromDate,
    int? statusId,
    int? requestTypeId,
    bool clearFromDate = false,
    bool clearStatus = false,
    bool clearRequestType = false,
  }) async {
    emit(
      state.copyWith(
        fromDate: fromDate,
        filterStatusId: statusId,
        filterRequestTypeId: requestTypeId,
        clearFromDate: clearFromDate,
        clearStatus: clearStatus,
        clearRequestType: clearRequestType,
      ),
    );
    await load();
  }

  Future<void> showAll() async {
    emit(
      state.copyWith(
        clearFromDate: true,
        clearStatus: true,
        clearRequestType: true,
        query: '',
      ),
    );
    await load();
  }

  Future<EmployeeRequest?> fetchDetail(int id) async {
    try {
      return await _getRequestById(id);
    } catch (_) {
      return state.byId('$id');
    }
  }

  Future<String?> createRequest({
    required int requestType,
    required Map<String, dynamic> fields,
  }) async {
    try {
      await _createEmployeeRequest(
        requestType: requestType,
        fields: fields,
      );
      await load();
      return null;
    } on ApiException catch (e) {
      return _apiErr(e);
    } catch (e) {
      return 'Failed to create request: $e';
    }
  }

  Future<String?> updateRequest({
    required int id,
    required Map<String, dynamic> fields,
  }) async {
    try {
      await _updateEmployeeRequest(id: id, fields: fields);
      await load();
      return null;
    } on ApiException catch (e) {
      return _apiErr(e);
    } catch (e) {
      return 'Failed to update request: $e';
    }
  }

  Future<String?> cancelRequest(int id) async {
    try {
      await _cancelEmployeeRequest(id);
      await load();
      return null;
    } on ApiException catch (e) {
      return _apiErr(e);
    } catch (e) {
      return 'Failed to cancel request: $e';
    }
  }

  String _apiErr(ApiException e) {
    final detail = e.errors
        .map((x) => x.trim())
        .where((x) => x.isNotEmpty && x != 'null')
        .join('\n');
    final msg = e.message.trim().isEmpty ? 'Invalid data' : e.message.trim();
    if (detail.isEmpty) {
      return e.statusCode == null ? msg : '$msg (${e.statusCode})';
    }
    return '$msg\n$detail';
  }
}
