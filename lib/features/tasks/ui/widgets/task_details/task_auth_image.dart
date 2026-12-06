import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_attachment_open.dart';

/// Loads attachment image bytes through Dio (auth) then shows them.
class TaskAuthImage extends StatefulWidget {
  const TaskAuthImage({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = 8,
  });

  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;

  @override
  State<TaskAuthImage> createState() => _TaskAuthImageState();
}

class _TaskAuthImageState extends State<TaskAuthImage> {
  late final Future<Uint8List?> _bytesFuture = loadTaskAttachmentBytes(
    widget.path,
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return FutureBuilder<Uint8List?>(
      future: _bytesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return SizedBox(
            width: widget.width,
            height: widget.height,
            child: const Center(
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        final bytes = snapshot.data;
        if (bytes == null) {
          return SizedBox(
            width: widget.width,
            height: widget.height,
            child: Icon(
              Icons.broken_image_outlined,
              color: scheme.onSurfaceVariant,
            ),
          );
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: Image.memory(
            bytes,
            width: widget.width,
            height: widget.height,
            fit: widget.fit,
          ),
        );
      },
    );
  }
}
