import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_notification_bell.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_signal_icon.dart';

/// Top bar: profile avatar (left), title (center), bell + optional signal (right).
class TrackerPageHeader extends StatelessWidget {
  const TrackerPageHeader({
    super.key,
    required this.title,
    required this.onProfile,
    this.onSignal,
    this.showSignal = false,
  });

  final String title;
  final VoidCallback onProfile;
  final VoidCallback? onSignal;
  final bool showSignal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: SizedBox(
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: onProfile,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: TrackerColors.surface,
                    border: Border.all(color: TrackerColors.border),
                  ),
                  child: Icon(
                    Icons.person,
                    size: 18,
                    color: TrackerColors.textMuted,
                  ),
                ),
              ),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: TrackerColors.primary,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TrackerNotificationBell(color: TrackerColors.primary),
                  if (showSignal) TrackerSignalIcon(onPressed: onSignal),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
