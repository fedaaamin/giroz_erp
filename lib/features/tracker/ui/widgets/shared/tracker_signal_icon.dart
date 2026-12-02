import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/theme/tracker_colors.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/shared/tracker_connectivity_builder.dart';

/// Cellular signal icon that reflects connectivity; tap runs [onPressed].
class TrackerSignalIcon extends StatelessWidget {
  const TrackerSignalIcon({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TrackerConnectivityBuilder(
      builder: (context, online) => IconButton(
        onPressed: onPressed,
        icon: Icon(
          online ? Icons.signal_cellular_alt : Icons.signal_cellular_off,
          color: TrackerColors.primary,
          size: 22,
        ),
      ),
    );
  }
}
