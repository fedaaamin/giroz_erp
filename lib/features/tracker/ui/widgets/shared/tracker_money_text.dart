import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';

/// Currency text with Western digits.
class TrackerMoneyText extends StatelessWidget {
  const TrackerMoneyText(this.value, {super.key, this.style, this.color});

  final num value;
  final TextStyle? style;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final baseStyle =
        style ?? const TextStyle(fontWeight: FontWeight.w700, fontSize: 16);
    return Text(Money.format(value), style: baseStyle.copyWith(color: color));
  }
}
