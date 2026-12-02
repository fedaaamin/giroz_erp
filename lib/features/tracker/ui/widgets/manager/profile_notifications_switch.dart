import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// Local demo toggle for push notifications (field_force More settings).
class ProfileNotificationsSwitch extends StatefulWidget {
  const ProfileNotificationsSwitch({super.key});

  @override
  State<ProfileNotificationsSwitch> createState() =>
      _ProfileNotificationsSwitchState();
}

class _ProfileNotificationsSwitchState
    extends State<ProfileNotificationsSwitch> {
  bool _enabled = true;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return SwitchListTile(
      title: Text(l10n.notifications),
      value: _enabled,
      onChanged: (value) => setState(() => _enabled = value),
    );
  }
}
