import 'package:flutter/material.dart';
import 'package:giroz_erp/core/widgets/app_pull_refresh.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_load_more_list.dart';
import 'package:giroz_erp/features/sales/ui/widgets/common/sales_load_more_spinner.dart';

class SalesLoadMoreListState extends State<SalesLoadMoreList> {
  final ScrollController _controller = ScrollController();
  bool _loadMoreQueued = false;

  @override
  void initState() {
    super.initState();
    _scheduleNearEndCheck();
  }

  @override
  void didUpdateWidget(covariant SalesLoadMoreList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemCount == widget.itemCount || widget.loadingMore) return;
    _scheduleNearEndCheck();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: _finite(constraints.maxWidth),
          height: _finite(constraints.maxHeight),
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScrollNotification,
            child: AppPullRefresh(
              onRefresh: widget.onRefresh,
              child: _scrollView(context),
            ),
          ),
        );
      },
    );
  }

  Widget _scrollView(BuildContext context) {
    return SingleChildScrollView(
      controller: _controller,
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: widget.padding,
        child: Column(children: _rows(context)),
      ),
    );
  }

  List<Widget> _rows(BuildContext context) {
    final rows = <Widget>[];
    for (var index = 0; index < widget.itemCount; index++) {
      if (index > 0) rows.add(widget.separatorBuilder(context, index));
      rows.add(widget.itemBuilder(context, index));
    }
    if (widget.loadingMore) rows.add(const SalesLoadMoreSpinner());
    return rows;
  }

  bool _onScrollNotification(ScrollNotification notification) {
    _queueLoadMore(notification.metrics);
    return false;
  }

  void _scheduleNearEndCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      _queueLoadMore(_controller.position);
    });
  }

  void _queueLoadMore(ScrollMetrics metrics) {
    if (_loadMoreQueued || widget.loadingMore) return;
    if (!metrics.hasContentDimensions) return;
    final nearEnd = metrics.maxScrollExtent > 0 && metrics.extentAfter <= 280;
    final shortList = metrics.maxScrollExtent <= 0;
    if (!nearEnd && !shortList) return;
    _loadMoreQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMoreQueued = false;
      if (!mounted || widget.loadingMore) return;
      widget.onNearEnd();
    });
  }

  double? _finite(double value) => value.isFinite ? value : null;
}
