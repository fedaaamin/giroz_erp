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
  });

  final ListStatus status;
  final List<T> items;
  final List<T> visibleItems;
  final String query;
  final String? statusFilter;
  final String? errorMessage;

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
  }) {
    return ListViewState<T>(
      status: status ?? this.status,
      items: items ?? this.items,
      visibleItems: visibleItems ?? this.visibleItems,
      query: query ?? this.query,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props =>
      [status, items, visibleItems, query, statusFilter, errorMessage];
}
