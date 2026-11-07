import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_details_fact_tile.dart';

class RequestDetailsFactGrid extends StatelessWidget {
  const RequestDetailsFactGrid({
    super.key,
    required this.items,
    required this.accent,
  });

  final List<({IconData icon, String label, String value})> items;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final item in items)
              SizedBox(
                width: tileWidth,
                child: RequestDetailsFactTile(
                  icon: item.icon,
                  label: item.label,
                  value: item.value,
                  accent: accent,
                ),
              ),
          ],
        );
      },
    );
  }
}
