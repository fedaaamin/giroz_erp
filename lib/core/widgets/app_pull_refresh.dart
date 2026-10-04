import 'package:flutter/material.dart';

/// Pull-to-refresh used across the app. Same pattern as the HR dashboard:
/// the pull indicator, plus a thin line at the top while data reloads.
class AppPullRefresh extends StatefulWidget {
  const AppPullRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.refreshing = false,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final bool refreshing;

  @override
  State<AppPullRefresh> createState() => _AppPullRefreshState();
}

class _AppPullRefreshState extends State<AppPullRefresh> {
  bool _pulling = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RefreshIndicator(onRefresh: _refresh, child: widget.child),
        if (_showLine)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 2),
          ),
      ],
    );
  }

  bool get _showLine => widget.refreshing || _pulling;

  Future<void> _refresh() async {
    _setPulling(true);
    try {
      await widget.onRefresh();
    } finally {
      _setPulling(false);
    }
  }

  void _setPulling(bool value) {
    if (!mounted || _pulling == value) return;
    setState(() => _pulling = value);
  }
}
