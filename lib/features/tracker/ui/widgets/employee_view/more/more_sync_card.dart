import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_primary_button.dart';

/// Last sync time plus the manual "sync now" button.
class MoreSyncCard extends StatelessWidget {
  const MoreSyncCard({
    super.key,
    required this.l10n,
    required this.syncedAt,
    required this.busy,
    required this.onSync,
  });

  final TrackerL10n l10n;
  final DateTime? syncedAt;
  final bool busy;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final syncedTime = syncedAt;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return TrackerCard(
      soft: false,
      child: Column(
        children: [
          const Icon(
            Icons.cloud_sync_outlined,
            size: 40,
            color: AppColors.secondary,
          ),
          const SizedBox(height: 8),
          Text(
            syncedTime == null
                ? l10n.lastSynced
                : l10n.lastSyncToday(AppFormat.time(syncedTime)),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDark
                  ? scheme.onSurfaceVariant
                  : AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          TrackerPrimaryButton(
            label: l10n.syncData,
            icon: Icons.sync,
            loading: busy,
            onPressed: onSync,
          ),
        ],
      ),
    );
  }
}
