import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_section_title.dart';

/// Titled list of customer names (completed or remaining visits).
class RepVisitListSection extends StatelessWidget {
  const RepVisitListSection({
    super.key,
    required this.title,
    required this.customerNames,
    required this.icon,
    required this.iconColor,
  });

  final String title;
  final List<String> customerNames;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ManagerSectionTitle(title),
        const SizedBox(height: 8),
        if (customerNames.isEmpty)
          Text('—', style: TextStyle(color: TrackerColors.textMuted))
        else
          for (final name in customerNames)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ManagerCard(
                child: Row(
                  children: [
                    Icon(icon, color: iconColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
