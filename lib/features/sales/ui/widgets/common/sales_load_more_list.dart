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
    final spinnerSlots = widget.loadingMore ? 1 : 0;
    return ListView.separated(
      controller: _controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: widget.padding,
      itemCount: widget.itemCount + spinnerSlots,
      separatorBuilder: (context, index) {
        if (index >= widget.itemCount - 1) {
          return const SizedBox.shrink();
        }
        return widget.separatorBuilder(context, index);
      },
      itemBuilder: (context, index) {
        if (index >= widget.itemCount) {
          return const SalesLoadMoreSpinner();
        }
        return widget.itemBuilder(context, index);
      },
    );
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
