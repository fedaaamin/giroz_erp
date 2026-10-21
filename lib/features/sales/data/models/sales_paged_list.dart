import 'package:equatable/equatable.dart';

class SalesPagedList<T> extends Equatable {
  const SalesPagedList({
    required this.items,
    required this.pageNumber,
    required this.hasNextPage,
  });

  static const int pageSize = 20;

  final List<T> items;
  final int pageNumber;
  final bool hasNextPage;

  @override
  List<Object?> get props => [items, pageNumber, hasNextPage];
}
