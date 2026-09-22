import 'package:flutter/material.dart';

class CreateRequestFileField extends StatelessWidget {
  const CreateRequestFileField({
    super.key,
    required this.labelText,
    required this.fileName,
    required this.onPressed,
    required this.foregroundColor,
  });

  final String labelText;
  final String? fileName;
  final VoidCallback onPressed;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.attach_file_rounded),
      label: Text(
        fileName ?? labelText,
        overflow: TextOverflow.ellipsis,
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        alignment: Alignment.centerLeft,
        foregroundColor: foregroundColor,
      ),
    );
  }
}
