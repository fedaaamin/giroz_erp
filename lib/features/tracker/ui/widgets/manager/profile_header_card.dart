import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_status_chip.dart';

/// Avatar, name and role chip.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.displayName,
    required this.roleLabel,
  });

  final String displayName;
  final String roleLabel;

  @override
  Widget build(BuildContext context) {
    return ManagerCard(
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: TrackerColors.primarySoft,
            child: Text(
              displayName.isEmpty ? '?' : displayName.characters.first,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: TrackerColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            displayName,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: TrackerColors.text,
            ),
          ),
          const SizedBox(height: 4),
          ManagerStatusChip(label: roleLabel, tone: ManagerChipTone.info),
        ],
      ),
    );
  }
}
