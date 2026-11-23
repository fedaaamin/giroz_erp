import 'package:flutter/widgets.dart';

/// Shared load-more scroll logic for request list bodies.
/// Host state implements [canLoadMore] and [loadMore].
mixin LoadMoreScrollMixin<T extends StatefulWidget> on State<T> {
  static const _nearEndDistance = 320.0;

  final ScrollController scrollController = ScrollController();
  bool _loadMoreQueued = false;
  int _lastItemCount = 0;

  /// True when cubit is idle and has another page.
  bool get canLoadMore;

  void loadMore();

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_onScrollOffset);
  }

  @override
  void dispose() {
    scrollController
      ..removeListener(_onScrollOffset)
      ..dispose();
    super.dispose();
  }

  /// Use as `NotificationListener.onNotification`.
  bool onScrollNotification(ScrollNotification notification) {
    _queueLoadMore(notification.metrics);
    return false;
  }

  /// Call from BlocConsumer listener when list size or paging changes.
  void onListChanged({
    required int itemCount,
    required bool loadingMore,
    required bool hasNextPage,
  }) {
    if (loadingMore) return;
    if (itemCount == _lastItemCount && !hasNextPage) return;
    _lastItemCount = itemCount;
    _scheduleNearEndCheck();
  }

  void _onScrollOffset() {
    if (!scrollController.hasClients) return;
    _queueLoadMore(scrollController.position);
  }

  void _scheduleNearEndCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scrollController.hasClients) return;
      _queueLoadMore(scrollController.position);
    });
  }

  void _queueLoadMore(ScrollMetrics metrics) {
    if (_loadMoreQueued) return;
    if (!metrics.hasContentDimensions) return;
    if (!canLoadMore) return;

    final nearEnd =
        metrics.maxScrollExtent > 0 && metrics.extentAfter <= _nearEndDistance;
    final shortList = metrics.maxScrollExtent <= 0;
    if (!nearEnd && !shortList) return;

    _loadMoreQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMoreQueued = false;
      if (!mounted) return;
      loadMore();
    });
  }
}
