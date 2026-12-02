import 'package:flutter/material.dart';

/// Temporary body for Tracker tabs until real screens are built.
class TrackerPlaceholderBody extends StatelessWidget {
  const TrackerPlaceholderBody({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}
