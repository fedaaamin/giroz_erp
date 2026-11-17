import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Rebuilds only this subtree on a timer (not the whole page).
class HrLiveClock extends StatefulWidget {
  const HrLiveClock({
    super.key,
    required this.builder,
    this.tickInterval = const Duration(seconds: 30),
  });

  final Widget Function(BuildContext context, DateTime now) builder;
  final Duration tickInterval;

  @override
  State<HrLiveClock> createState() => _HrLiveClockState();
}

class _HrLiveClockState extends State<HrLiveClock> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(widget.tickInterval, (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _now);
}

/// Single formatted live clock text.
class HrLiveClockText extends StatelessWidget {
  const HrLiveClockText({
    super.key,
    required this.pattern,
    this.style,
    this.tickInterval = const Duration(seconds: 30),
  });

  final String pattern;
  final TextStyle? style;
  final Duration tickInterval;

  @override
  Widget build(BuildContext context) {
    return HrLiveClock(
      tickInterval: tickInterval,
      builder: (context, now) {
        return Text(
          DateFormat(pattern).format(now),
          style: style,
        );
      },
    );
  }
}
