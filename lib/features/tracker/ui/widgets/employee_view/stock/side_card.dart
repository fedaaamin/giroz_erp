import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';

/// Glass card — same surface as HR employee cards.
class SideCard extends StatelessWidget {
  const SideCard({super.key, required this.accent, required this.child});

  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TrackerCard(
      soft: false,
      accent: accent,
      padding: EdgeInsets.zero,
      child: child,
    );
  }
}
