import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

/// Error dialog with optional retry.
class TrackerFailDialog extends StatelessWidget {
  const TrackerFailDialog({
    super.key,
    required this.message,
    required this.l10n,
    this.onRetry,
  });

  final String message;
  final TrackerL10n l10n;
  final VoidCallback? onRetry;

  static bool isOfflineMessage(String message) {
    final lower = message.toLowerCase();
    return lower.contains('لا يوجد اتصال') || lower.contains('no connection');
  }

  static Future<void> show(
    BuildContext context, {
    required String message,
    required TrackerL10n l10n,
    VoidCallback? onRetry,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) =>
          TrackerFailDialog(message: message, l10n: l10n, onRetry: onRetry),
    );
  }

  @override
  Widget build(BuildContext context) {
    final offline = isOfflineMessage(message);
    return AlertDialog(
      title: Text(
        offline ? l10n.actionNotSaved : l10n.actionFailed,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        if (onRetry != null)
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              onRetry!();
            },
            child: Text(l10n.retry),
          ),
      ],
    );
  }
}
