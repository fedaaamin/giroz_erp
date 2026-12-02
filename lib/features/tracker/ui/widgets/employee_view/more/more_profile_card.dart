import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/ui/helpers/tracker_current_user.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/employee_view/stock/side_card.dart';

/// Name and id of the signed-in salesman.
class MoreProfileCard extends StatelessWidget {
  const MoreProfileCard({super.key, required this.user, required this.l10n});

  final TrackerCurrentUser? user;
  final TrackerL10n l10n;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return SideCard(
      accent: AppColors.secondary,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            TrackerUi.iconBubble(
              icon: Icons.person_rounded,
              color: AppColors.secondary,
              size: 56,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.name(l10n.isAr) ?? l10n.noProfileData,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark ? scheme.onSurface : AppColors.onSurface,
                    ),
                  ),
                  if (user != null)
                    Text(
                      'ID: ${user!.id}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? scheme.onSurfaceVariant
                            : AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
