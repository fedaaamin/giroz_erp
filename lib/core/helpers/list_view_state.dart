import 'package:equatable/equatable.dart';

enum ListStatus { initial, loading, success, failure }

class ListViewState<T> extends Equatable {
  const ListViewState({
    this.status = ListStatus.initial,
    this.items = const [],
    this.visibleItems = const [],
    this.query = '',
    this.statusFilter,
    this.errorMessage,
    this.pageNumber = 1,
    this.hasNextPage = false,
    this.loadingMore = false,
  });

  final ListStatus status;
  final List<T> items;
  final List<T> visibleItems;
  final String query;
  final String? statusFilter;
  final String? errorMessage;
  final int pageNumber;
  final bool hasNextPage;
  final bool loadingMore;

  bool get isLoading => status == ListStatus.loading;
  bool get hasError => status == ListStatus.failure;

  ListViewState<T> copyWith({
    ListStatus? status,
    List<T>? items,
    List<T>? visibleItems,
    String? query,
    String? statusFilter,
    bool clearStatusFilter = false,
    String? errorMessage,
    bool clearError = false,
    int? pageNumber,
    bool? hasNextPage,
    bool? loadingMore,
  }) {
    return ListViewState<T>(
      status: status ?? this.status,
      items: items ?? this.items,
      visibleItems: visibleItems ?? this.visibleItems,
      query: query ?? this.query,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      pageNumber: pageNumber ?? this.pageNumber,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      loadingMore: loadingMore ?? this.loadingMore,
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        visibleItems,
        query,
        statusFilter,
        errorMessage,
        pageNumber,
        hasNextPage,
        loadingMore,
      ];
}
