import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/hr_requests/data/models/employee_request.dart';
import 'package:giroz_erp/features/hr_requests/data/repos/hr_requests_repository.dart';
import 'package:giroz_erp/features/hr_requests/logic/cubit/my_requests_state.dart';

class MyRequestsCubit extends Cubit<MyRequestsState> {
  MyRequestsCubit({required HrRequestsRepository repository})
    : _repository = repository,
      super(const MyRequestsState());

  final HrRequestsRepository _repository;

  static const _pageSize = 20;

  Future<void> bootstrap() async {
    emit(state.copyWith(status: MyRequestsStatus.loading, clearError: true));
    await Future.wait([
      loadRequestTypes(),
      loadFilterLookups(),
    ]);
    await load();
  }

  Future<void> loadRequestTypes({bool force = false}) async {
    if (!force && state.requestTypes.isNotEmpty) return;
    try {
      final types = await _repository.getRequestTypes();
      if (isClosed) return;
      emit(state.copyWith(requestTypes: types, clearError: true));
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          requestTypes: const [],
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          requestTypes: const [],
          errorMessage: 'Failed to load request types: $e',
        ),
      );
    }
  }

  Future<void> loadFilterLookups({bool force = false}) async {
    if (isClosed) return;
    if (!force && (state.lookupsLoaded || state.lookupsLoading)) return;
    emit(state.copyWith(lookupsLoading: true));
    try {
      final lookups = await _repository.getFilterLookups();
      if (isClosed) return;
      emit(
        state.copyWith(
          lookups: lookups,
          lookupsLoading: false,
          lookupsLoaded: true,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(lookupsLoading: false));
    }
  }

  Future<void> load() async {
    await _loadPage(
      pageNumber: 1,
      requestType: state.filterRequestTypeId,
      status: state.filterStatusId,
      fromDate: state.fromDate,
    );
  }

  Future<void> _loadPage({
    required int pageNumber,
    required int? requestType,
    required int? status,
    required DateTime? fromDate,
    bool append = false,
  }) async {
    emit(
      state.copyWith(
        status: append ? state.status : MyRequestsStatus.loading,
        pageNumber: append ? state.pageNumber : 1,
        hasNextPage: append ? state.hasNextPage : false,
        loadingMore: append,
        clearError: true,
      ),
    );
    try {
      final page = await _repository.getRequests(
        pageNumber: pageNumber,
        pageSize: _pageSize,
        requestType: requestType,
        status: status,
        fromDate: fromDate,
      );

      if (isClosed) return;
      if (append && page.items.isEmpty) {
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
          apiItems: append ? [...state.apiItems, ...page.items] : page.items,
          pageNumber: pageNumber,
          hasNextPage: _hasMore(page),
          loadingMore: false,
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: append ? state.status : MyRequestsStatus.failure,
          loadingMore: false,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: append ? state.status : MyRequestsStatus.failure,
          loadingMore: false,
          errorMessage: append
              ? 'Failed to load more requests'
              : 'Failed to load requests',
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (isClosed) return;
    if (state.loadingMore || !state.hasNextPage || state.isLoading) return;

    await _loadPage(
      pageNumber: state.pageNumber + 1,
      requestType: state.filterRequestTypeId,
      status: state.filterStatusId,
      fromDate: state.fromDate,
      append: true,
    );
  }

  bool _hasMore(PagedEmployeeRequests page) {
    if (page.items.isEmpty) return false;
    return page.hasNextPage ||
        (page.totalPages > 0 && page.pageNumber < page.totalPages) ||
        page.items.length >= _pageSize;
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
    final nextFromDate = clearFromDate ? null : (fromDate ?? state.fromDate);
    final nextStatusId =
        clearStatus ? null : (statusId ?? state.filterStatusId);
    final nextRequestTypeId = clearRequestType
        ? null
        : (requestTypeId ?? state.filterRequestTypeId);

    emit(
      state.copyWith(
        fromDate: nextFromDate,
        filterStatusId: nextStatusId,
        filterRequestTypeId: nextRequestTypeId,
        clearFromDate: clearFromDate,
        clearStatus: clearStatus,
        clearRequestType: clearRequestType,
      ),
    );
    await _loadPage(
      pageNumber: 1,
      requestType: nextRequestTypeId,
      status: nextStatusId,
      fromDate: nextFromDate,
    );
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
    await _loadPage(
      pageNumber: 1,
      requestType: null,
      status: null,
      fromDate: null,
    );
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
