import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/models/request_status_option.dart';
import 'package:giroz_erp/features/hr_requests/data/repos/hr_requests_repository.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_state.dart';

class MyRequestsCubit extends Cubit<MyRequestsState> {
  MyRequestsCubit({required HrRequestsRepository repository})
    : _repository = repository,
      super(const MyRequestsState());

  final HrRequestsRepository _repository;

  static const _pageSize = 20;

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
      final types = await _repository.getRequestTypes();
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
        pageNumber: 1,
        hasNextPage: false,
        loadingMore: false,
        clearError: true,
      ),
    );
    try {
      final page = await _repository.getRequests(
        pageNumber: 1,
        pageSize: _pageSize,
        requestType: state.filterRequestTypeId,
        status: state.filterStatusId,
        fromDate: state.fromDate,
      );

      if (isClosed) return;
      emit(
        state.copyWith(
          status: MyRequestsStatus.ready,
          apiItems: page.items,
          statusOptions: _mergeStatuses(page.items),
          pageNumber: page.pageNumber,
          hasNextPage: _hasMore(page),
          loadingMore: false,
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: MyRequestsStatus.failure,
          loadingMore: false,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: MyRequestsStatus.failure,
          loadingMore: false,
          errorMessage: 'Failed to load requests',
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (isClosed) return;
    if (state.loadingMore || !state.hasNextPage || state.isLoading) return;

    emit(state.copyWith(loadingMore: true, clearError: true));
    try {
      final nextPage = state.pageNumber + 1;
      final page = await _repository.getRequests(
        pageNumber: nextPage,
        pageSize: _pageSize,
        requestType: state.filterRequestTypeId,
        status: state.filterStatusId,
        fromDate: state.fromDate,
      );
      if (isClosed) return;
      if (page.items.isEmpty) {
        emit(
          state.copyWith(
            hasNextPage: false,
            loadingMore: false,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: MyRequestsStatus.ready,
          apiItems: [...state.apiItems, ...page.items],
          statusOptions: _mergeStatuses(page.items),
          pageNumber: page.pageNumber,
          hasNextPage: _hasMore(page),
          loadingMore: false,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          loadingMore: false,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          loadingMore: false,
          errorMessage: 'Failed to load more requests',
        ),
      );
    }
  }

  bool _hasMore(PagedEmployeeRequests page) {
    if (page.items.isEmpty) return false;
    return page.hasNextPage ||
        (page.totalPages > 0 && page.pageNumber < page.totalPages) ||
        page.items.length >= _pageSize;
  }

  List<RequestStatusOption> _mergeStatuses(List<EmployeeRequest> items) {
    final byId = <int, RequestStatusOption>{
      for (final s in state.statusOptions.isEmpty
          ? _defaultStatuses
          : state.statusOptions)
        s.id: s,
    };
    for (final item in items) {
      final id = item.status;
      final name = (item.statusName ?? '').trim();
      if (id != null && name.isNotEmpty) {
        byId[id] = RequestStatusOption(id: id, name: name);
      }
    }
    return byId.values.toList()..sort((a, b) => a.id.compareTo(b.id));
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
      return await _repository.getRequestById(id);
    } catch (_) {
      return state.byId('$id');
    }
  }

  Future<String?> createRequest({
    required int requestType,
    required Map<String, dynamic> fields,
  }) async {
    try {
      await _repository.createRequest(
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
      await _repository.updateRequest(id: id, fields: fields);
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
      await _repository.cancelRequest(id);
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
