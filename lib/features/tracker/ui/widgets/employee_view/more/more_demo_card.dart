import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/tracker/data/mock/tracker_mock_datasource.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_card.dart';

/// field_force demo switches: offline / mock GPS / other device.
class MoreDemoCard extends StatelessWidget {
  const MoreDemoCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final mock = sl<TrackerMockDatasource>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return TrackerCard(
      soft: false,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(
              l10n.demoBanner,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isDark ? scheme.onSurface : AppColors.onSurface,
              ),
            ),
          ),
          const Divider(height: 1),
          ValueListenableBuilder<bool>(
            valueListenable: mock.onlineListenable,
            builder: (context, online, _) {
              return SwitchListTile(
                title: Text(l10n.demoOffline),
                value: !online,
                onChanged: (offline) => mock.online = !offline,
              );
            },
          ),
          ValueListenableBuilder<bool>(
            valueListenable: mock.simulateMockGpsListenable,
            builder: (context, mockGps, _) {
              return SwitchListTile(
                title: Text(l10n.demoMockGps),
                value: mockGps,
                onChanged: (value) => mock.simulateMockGps = value,
              );
            },
          ),
          ValueListenableBuilder<bool>(
            valueListenable: mock.simulateOtherDeviceListenable,
            builder: (context, otherDevice, _) {
              return SwitchListTile(
                title: Text(l10n.simulateOtherDevice),
                value: otherDevice,
                onChanged: (value) => mock.simulateOtherDevice = value,
              );
            },
          ),
        ],
      ),
    );
  }
}
