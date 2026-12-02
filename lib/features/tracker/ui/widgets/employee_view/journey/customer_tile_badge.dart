import 'package:flutter/material.dart';

/// Sequence / status badge on a route stop card.
class CustomerTileBadge extends StatelessWidget {
  const CustomerTileBadge({
    super.key,
    required this.color,
    required this.done,
    required this.hasTasks,
    required this.topOutstanding,
    required this.sequence,
  });

  final Color color;
  final bool done;
  final bool hasTasks;
  final bool topOutstanding;
  final int sequence;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: done
          ? Icon(Icons.check_rounded, color: color, size: 22)
          : hasTasks && !topOutstanding
          ? Icon(Icons.assignment_outlined, color: color, size: 20)
          : topOutstanding
          ? Icon(
              Icons.account_balance_wallet_outlined,
              color: color,
              size: 20,
            )
          : Text(
              '$sequence',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: color,
                fontSize: 15,
              ),
            ),
    );
  }
}
