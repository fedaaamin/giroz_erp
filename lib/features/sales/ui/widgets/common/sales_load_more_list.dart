import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_load_more_spinner.dart';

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
  State<SalesLoadMoreList> createState() => _SalesLoadMoreListState();
}

class _SalesLoadMoreListState extends State<SalesLoadMoreList> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    _scheduleNearEndCheck();
  }

  @override
  void didUpdateWidget(covariant SalesLoadMoreList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemCount == widget.itemCount) return;
    if (widget.loadingMore) return;
    _scheduleNearEndCheck();
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.itemCount + (widget.loadingMore ? 1 : 0);
    return AppPullRefresh(
      onRefresh: widget.onRefresh,
      child: ListView.separated(
        controller: _controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: widget.padding,
        itemCount: count,
        separatorBuilder: widget.separatorBuilder,
        itemBuilder: _buildRow,
      ),
    );
  }

  Widget _buildRow(BuildContext context, int index) {
    if (index >= widget.itemCount) return const SalesLoadMoreSpinner();
    return widget.itemBuilder(context, index);
  }

  void _scheduleNearEndCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.loadingMore) return;
      _onScroll();
    });
  }

  void _onScroll() {
    if (!_controller.hasClients || widget.loadingMore) return;
    final position = _controller.position;
    final filled = position.maxScrollExtent > 0;
    if (filled && position.extentAfter > 280) return;
    widget.onNearEnd();
  }
}
