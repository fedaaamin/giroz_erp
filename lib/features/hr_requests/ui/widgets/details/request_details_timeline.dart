import 'package:flutter/material.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_details_section_label.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_details_timeline_item.dart';

class RequestDetailsTimeline extends StatelessWidget {
  const RequestDetailsTimeline({
    super.key,
    required this.title,
    required this.items,
    required this.accent,
  });

  final String title;
  final List<({String title, String subtitle, bool isAlert})> items;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RequestDetailsSectionLabel(label: title, accent: accent),
        const SizedBox(height: 14),
        for (var i = 0; i < items.length; i++)
          RequestDetailsTimelineItem(
            title: items[i].title,
            subtitle: items[i].subtitle,
            isLast: i == items.length - 1,
            isAlert: items[i].isAlert,
            accent: accent,
          ),
      ],
    );
  }
}
