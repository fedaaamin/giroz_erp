import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/ui/tracker_l10n.dart';

class ApprovalActionButtons extends StatelessWidget {
  const ApprovalActionButtons({
    super.key,
    required this.deciding,
    required this.onApprove,
    required this.onReject,
  });

  final bool deciding;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackerL10n.of(context);
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: deciding ? null : onReject,
            child: Text(l10n.reject),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton(
            onPressed: deciding ? null : onApprove,
            child: Text(l10n.approve),
          ),
        ),
      ],
    );
  }
}
