import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_notification_bell.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_signal_icon.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.title,
    required this.onProfile,
    required this.onSignal,
  });

  final String title;
  final VoidCallback onProfile;
  final VoidCallback onSignal;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        child: SizedBox(
          height: 48,
          child: Row(
            children: [
              InkWell(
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
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: TrackerColors.primary,
                  ),
                ),
              ),
              TrackerNotificationBell(color: TrackerColors.primary),
              TrackerSignalIcon(onPressed: onSignal),
            ],
          ),
        ),
      ),
    );
  }
}
