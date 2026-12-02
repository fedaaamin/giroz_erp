import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/manager_section_title.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/team_roster_tile.dart';

/// Draggable bottom sheet listing every rep on the team map.
class TeamRosterSheet extends StatelessWidget {
  const TeamRosterSheet({
    super.key,
    required this.positions,
    required this.onRepTap,
  });

  final List<RepPosition> positions;
  final ValueChanged<String> onRepTap;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final scheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    return DraggableScrollableSheet(
      initialChildSize: 0.28,
      minChildSize: 0.18,
      maxChildSize: 0.6,
      builder: (context, controller) => Material(
        color: Colors.transparent,
        elevation: 6,
        shadowColor: const Color(0xFF004AC6).withValues(alpha: 0.12),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(TrackerUi.radiusLg),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: DecoratedBox(
          // Same scaffold gradient as hub background — looks like one piece.
          decoration: BoxDecoration(
            gradient: AppColors.scaffoldGradient(brightness),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark
                        ? scheme.outlineVariant
                        : AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ManagerSectionTitle(l10n.team),
              for (final position in positions)
                TeamRosterTile(
                  position: position,
                  onTap: () => onRepTap(position.userId),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
