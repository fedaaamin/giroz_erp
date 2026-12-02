import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

/// Rebuilds when the device goes online/offline.
class TrackerConnectivityBuilder extends StatelessWidget {
  const TrackerConnectivityBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, bool online) builder;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ConnectivityResult>>(
      stream: Connectivity().onConnectivityChanged,
      builder: (context, snapshot) {
        final results = snapshot.data;
        final online =
            results == null || !results.contains(ConnectivityResult.none);
        return builder(context, online);
      },
    );
  }
}
