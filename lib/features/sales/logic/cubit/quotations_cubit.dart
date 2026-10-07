import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/helpers/list_view_state.dart';
import 'package:giroz_erp/features/sales/data/models/quotation.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_create_request.dart';
import 'package:giroz_erp/features/sales/data/models/quotation_form_lookups.dart';
import 'package:giroz_erp/features/sales/data/repos/sales_repository.dart';

class QuotationsCubit extends Cubit<ListViewState<Quotation>> {
  QuotationsCubit({required SalesRepository repository})
      : _repository = repository,
        super(const ListViewState<Quotation>());

  final SalesRepository _repository;

  String? associatedByFilter;

  static const statuses = ['Draft', 'Sent', 'Expired'];
  static const currencies = ['EGP', 'USD', 'EUR'];
  static const users = [
    'Sarah Jenkins',
    'Ahmed Hassan',
    'Omar Farouk',
    'Layla Mansour',
  ];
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
    emit(state.copyWith(status: ListStatus.loading, clearError: true));
    try {
      final items = await _repository.getQuotations();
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
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ListStatus.failure,
          errorMessage: 'Failed to load quotations',
        ),
      );
    }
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
  }

  Future<QuotationFormLookups> loadFormLookups({required String customerId}) {
    return _repository.getQuotationFormLookups(customerId: customerId);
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

  Future<void> update(Quotation quotation) async {
    final updated = await _repository.updateQuotation(quotation);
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
    return source.where((item) {
      final matchesStatus = status == null || item.status == status;
      final matchesUser =
          associatedBy == null || item.associatedBy == associatedBy;
      final matchesQuery = q.isEmpty ||
          item.number.toLowerCase().contains(q) ||
          item.customerName.toLowerCase().contains(q) ||
          item.status.toLowerCase().contains(q);
      return matchesStatus && matchesUser && matchesQuery;
    }).toList(growable: false);
  }
}
