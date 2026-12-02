import 'package:flutter/material.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/core/formatters.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_ui.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// "Last synced HH:mm" pill — light surfaces (HR / app chrome).
class TrackerSyncChip extends StatelessWidget {
  const TrackerSyncChip({
    super.key,
    required this.syncedAt,
    required this.l10n,
    this.onSync,
  });

  final DateTime? syncedAt;
  final TrackerL10n l10n;
  final VoidCallback? onSync;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final label = syncedAt == null
        ? '—'
        : '${l10n.lastSynced} ${AppFormat.time(syncedAt!)}';
    final fg = isDark ? scheme.onSurfaceVariant : AppColors.secondary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onSync,
        borderRadius: BorderRadius.circular(TrackerUi.radiusSm),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: isDark ? 0.18 : 0.1),
            borderRadius: BorderRadius.circular(TrackerUi.radiusSm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.sync_rounded, size: 14, color: fg),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: fg,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
