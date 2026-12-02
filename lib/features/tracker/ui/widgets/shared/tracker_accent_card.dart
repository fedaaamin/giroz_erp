import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';

/// Glass card with start-edge accent stripe (HR employee surface).
class TrackerAccentCard extends StatelessWidget {
  const TrackerAccentCard({
    super.key,
    required this.accent,
    required this.child,
    this.onTap,
    this.stripeWidth = 4,
  });

  final Color accent;
  final Widget child;
  final VoidCallback? onTap;
  final double stripeWidth;

  @override
  Widget build(BuildContext context) {
    return TrackerCard(
      soft: false,
      accent: accent,
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(color: accent, child: SizedBox(width: stripeWidth)),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
