import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/features/tracker/data/mock/tracker_mock_datasource.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_connectivity_builder.dart';

/// Red strip shown while the device or demo mock is offline.
class TrackerConnectionBanner extends StatelessWidget {
  const TrackerConnectionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    final mockOnline = sl.isRegistered<TrackerMockDatasource>()
        ? sl<TrackerMockDatasource>().onlineListenable
        : null;
    return TrackerConnectivityBuilder(
      builder: (context, deviceOnline) {
        Widget banner() {
          return Container(
            width: double.infinity,
            color: TrackerColors.danger,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              l10n.noConnection,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          );
        }

        if (mockOnline == null) {
          if (deviceOnline) return const SizedBox.shrink();
          return banner();
        }
        return ValueListenableBuilder<bool>(
          valueListenable: mockOnline,
          builder: (context, demoOnline, _) {
            if (deviceOnline && demoOnline) return const SizedBox.shrink();
            return banner();
          },
        );
      },
    );
  }
}
