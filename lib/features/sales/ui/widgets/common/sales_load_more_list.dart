import 'package:giroz_erp/features/sales/ui/widgets/common/sales_load_more_list_state.dart';
import 'package:flutter/material.dart';

class SalesLoadMoreList extends StatefulWidget {
  const SalesLoadMoreList({
    super.key,
    required this.onRefresh,
    required this.onNearEnd,
    required this.itemCount,
    required this.loadingMore,
    required this.itemBuilder,
    required this.separatorBuilder,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 96),
  });

  final Future<void> Function() onRefresh;
  final VoidCallback onNearEnd;
  final int itemCount;
  final bool loadingMore;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final Widget Function(BuildContext context, int index) separatorBuilder;
  final EdgeInsets padding;

  @override
  State<SalesLoadMoreList> createState() => SalesLoadMoreListState();
}
