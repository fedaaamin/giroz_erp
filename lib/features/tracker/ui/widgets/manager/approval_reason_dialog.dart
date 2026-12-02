import 'package:flutter/material.dart';

/// Asks for a free-text reason. Pops the text, or null when cancelled.
class ApprovalReasonDialog extends StatefulWidget {
  const ApprovalReasonDialog({super.key, required this.title});

  final String title;

  static Future<String?> show(BuildContext context, {required String title}) {
    return showDialog<String>(
      context: context,
      builder: (_) => ApprovalReasonDialog(title: title),
    );
  }

  @override
  State<ApprovalReasonDialog> createState() => _ApprovalReasonDialogState();
}

class _ApprovalReasonDialogState extends State<ApprovalReasonDialog> {
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(controller: _reasonController, autofocus: true),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('—'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _reasonController.text),
          child: const Text('OK'),
        ),
      ],
    );
  }
}
