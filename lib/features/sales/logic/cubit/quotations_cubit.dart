import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/auth/logic/cubit/auth_cubit.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_cubit.dart';
import 'package:giroz_erp/features/claims/sales_claim_access.dart';
import 'package:giroz_erp/features/claims/sales_list_scope.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation.dart';
import 'package:giroz_erp/features/sales/data/models/sales_order/sales_paged_list.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_convert_result.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_create_request.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_form_lookups.dart';
import 'package:giroz_erp/features/sales/data/models/quotation/quotation_update_request.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';

class QuotationsCubit extends Cubit<ListViewState<Quotation>> {
  QuotationsCubit({
    required SalesRepository repository,
    required ClaimsCubit claims,
    required AuthCubit auth,
  }) : _repository = repository,
       _claims = claims,
       _auth = auth,
       super(const ListViewState<Quotation>());

  final SalesRepository _repository;
  final ClaimsCubit _claims;
  final AuthCubit _auth;

  String? get _scopedSalesPersonId => SalesListScope.salesPersonId(
    claims: _claims,
    auth: _auth,
    canViewAll: SalesClaimAccess.canViewAllQuotations,
  );

  String? associatedByFilter;

  static const currencies = ['EGP', 'USD', 'EUR'];
  static const customers = [
    'Global Logistics Inc.',
    'Starlight Retail Group',
    'Apex Manufacturing',
    'Horizon Tech Solutions',
    'Al Noor Trading',
  ];
  static const paymentTerms = [
    'Net 15',
    'Net 30',
    'Net 45',
    'COD (Cash on Delivery)',
  ];

  bool get filtersActive =>
      state.query.trim().isNotEmpty ||
      state.statusFilter != null ||
      associatedByFilter != null;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: ListStatus.loading,
        clearError: true,
        pageNumber: 1,
        hasNextPage: false,
        loadingMore: false,
      ),
    );
    try {
      final page = await _repository.getQuotations(
        pageNumber: 1,
        searchTerm: state.query,
        salesPersonId: _scopedSalesPersonId,
      );
      _emitPage(page, replace: true);
    } on ApiException catch (error) {
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: error.message,
          loadingMore: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: 'Failed to load quotations',
          loadingMore: false,
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasNextPage || state.isLoading) return;
    emit(state.copyWith(loadingMore: true));
    try {
      final page = await _repository.getQuotations(
        pageNumber: state.pageNumber + 1,
        searchTerm: state.query,
        salesPersonId: _scopedSalesPersonId,
      );
      _emitPage(page, replace: false);
    } catch (_) {
      emit(state.copyWith(loadingMore: false));
    }
  }

  void _emitPage(SalesPagedList<Quotation> page, {required bool replace}) {
    final items = replace ? page.items : _appendQuotations(page.items);
    final added = items.length - state.items.length;
    emit(
      state.copyWith(
        status: ListStatus.success,
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          associatedByFilter,
        ),
        pageNumber: page.pageNumber,
        hasNextPage: replace ? page.hasNextPage : added > 0 && page.hasNextPage,
        loadingMore: false,
        clearError: true,
      ),
    );
  }

  List<Quotation> _appendQuotations(List<Quotation> incoming) {
    final ids = {for (final item in state.items) item.id};
    final next = List<Quotation>.of(state.items);
    for (final item in incoming) {
      if (item.id.isNotEmpty && !ids.add(item.id)) continue;
      next.add(item);
    }
    return next;
  }

  void search(String query) {
    emit(
      state.copyWith(
        query: query,
        visibleItems: _applyFilters(
          state.items,
          query,
          state.statusFilter,
          associatedByFilter,
        ),
      ),
    );
  }

  void filterByStatus(String? status) {
    emit(
      state.copyWith(
        statusFilter: status,
        clearStatusFilter: status == null,
        visibleItems: _applyFilters(
          state.items,
          state.query,
          status,
          associatedByFilter,
        ),
      ),
    );
  }

  void applyFilters({
    required String query,
    String? status,
    String? associatedBy,
  }) {
    associatedByFilter = associatedBy;
    emit(
      state.copyWith(
        query: query,
        statusFilter: status,
        clearStatusFilter: status == null,
        visibleItems: _applyFilters(state.items, query, status, associatedBy),
      ),
    );
    load();
  }

  void resetFilters() {
    associatedByFilter = null;
    emit(
      state.copyWith(
        query: '',
        clearStatusFilter: true,
        visibleItems: _applyFilters(state.items, '', null, null),
      ),
    );
    load();
  }

  Future<QuotationFormLookups> loadFormLookups({required String customerId}) {
    return _repository.getQuotationFormLookups(customerId: customerId);
  }

  Future<Quotation> fetchDetail(String id) async {
    final detail = await _repository.getQuotationById(id);
    final hasItem = state.items.any((item) => item.id == detail.id);
    final items = hasItem
        ? state.items
              .map((item) => item.id == detail.id ? detail : item)
              .toList(growable: false)
        : [detail, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          associatedByFilter,
        ),
      ),
    );
    return detail;
  }

  Future<String> downloadPdf(Quotation quotation) {
    return _repository.downloadQuotationPdf(
      id: quotation.id,
      fileName: quotation.number,
    );
  }

  Future<Quotation> create(QuotationCreateRequest request) async {
    final created = await _repository.createQuotation(request);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          associatedByFilter,
        ),
      ),
    );
    return created;
  }

  Future<void> add(Quotation quotation) async {
    final created = await _repository.addQuotation(quotation);
    final items = [created, ...state.items];
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          associatedByFilter,
        ),
      ),
    );
  }

  Future<Quotation> updateFromRequest(QuotationUpdateRequest request) async {
    final updated = await _repository.updateQuotation(request);
    _replaceOrReload(updated);
    return updated;
  }

  /// Sync list after sheet already saved via repository.
  void applyUpdated(Quotation updated) => _replaceOrReload(updated);

  Future<void> delete(String id) async {
    await _repository.deleteQuotation(id);
    final items = state.items
        .where((item) => item.id != id)
        .toList(growable: false);
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          associatedByFilter,
        ),
      ),
    );
  }

  Future<Quotation?> confirm(String id) async {
    final updated = await _repository.confirmQuotation(id);
    if (updated != null) {
      _replaceOrReload(updated);
      return updated;
    }
    await load();
    return null;
  }

  Future<QuotationConvertResult> convertToOrder(Quotation quotation) async {
    final result = await _repository.convertQuotationToOrder(quotation);
    await load();
    return result;
  }

  void _replaceOrReload(Quotation updated) {
    final items = state.items
        .map((e) => e.id == updated.id ? updated : e)
        .toList(growable: false);
    emit(
      state.copyWith(
        items: items,
        visibleItems: _applyFilters(
          items,
          state.query,
          state.statusFilter,
          associatedByFilter,
        ),
      ),
    );
  }

  List<Quotation> _applyFilters(
    List<Quotation> source,
    String query,
    String? status,
    String? associatedBy,
  ) {
    final q = query.trim().toLowerCase();
    return source
        .where((item) {
          final matchesStatus = status == null || item.status == status;
          final matchesUser =
              associatedBy == null || item.associatedBy == associatedBy;
          final matchesQuery =
              q.isEmpty ||
              item.number.toLowerCase().contains(q) ||
              item.customerName.toLowerCase().contains(q) ||
              item.status.toLowerCase().contains(q);
          return matchesStatus && matchesUser && matchesQuery;
        })
        .toList(growable: false);
  }
}
