import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/features/tasks/data/models/task_details/task_attachment.dart';
import 'package:giroz_erp/features/tasks/ui/widgets/task_details/task_attachment_url.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

bool isTaskAttachmentImage(TaskAttachment file) {
  final name = file.displayName.toLowerCase();
  return name.endsWith('.png') ||
      name.endsWith('.jpg') ||
      name.endsWith('.jpeg') ||
      name.endsWith('.gif') ||
      name.endsWith('.webp') ||
      file.preferredPath.toLowerCase().contains('isimage=true');
}

Future<Uint8List?> loadTaskAttachmentBytes(String path) async {
  final absolute = taskAttachmentUrl(path);
  if (absolute == null) return null;
  final client = sl<ApiClient>();
  try {
    final response = await client.dio.get<List<int>>(
      absolute,
      options: Options(
        responseType: ResponseType.bytes,
        followRedirects: true,
        validateStatus: (code) => code != null && code >= 200 && code < 400,
      ),
    );
    final data = response.data;
    if (data == null || data.isEmpty) return null;
    return Uint8List.fromList(data);
  } catch (_) {
    return null;
  }
}

Future<void> openTaskAttachment(
  BuildContext context,
  TaskAttachment file,
) async {
  final path = file.preferredPath;
  if (path.isEmpty || !context.mounted) return;

  if (isTaskAttachmentImage(file)) {
    final bytes = await loadTaskAttachmentBytes(path);
    if (!context.mounted) return;
    if (bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).imageLoadFailed)),
      );
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: Text(
              file.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                tooltip: AppLocalizations.of(context).downloadAttachment,
                onPressed: () => _downloadAndOpen(context, file),
                icon: const Icon(Icons.download_rounded),
              ),
            ],
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 4,
              child: Image.memory(bytes),
            ),
          ),
        ),
      ),
    );
    return;
  }

  await _downloadAndOpen(context, file);
}

Future<void> _downloadAndOpen(
  BuildContext context,
  TaskAttachment file,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    final saved = await _saveAttachment(file);
    if (!context.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.attachmentDownloaded)));
    await OpenFilex.open(saved);
  } catch (error) {
    if (!context.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.downloadFailed('$error'))));
  }
}

Future<String> _saveAttachment(TaskAttachment file) async {
  final bytes = await loadTaskAttachmentBytes(file.preferredPath);
  if (bytes == null) {
    throw StateError('Attachment not found');
  }
  final root = await getApplicationDocumentsDirectory();
  final dir = Directory(p.join(root.path, 'task_attachments'));
  if (!await dir.exists()) await dir.create(recursive: true);
  var name = file.displayName.trim();
  if (name.isEmpty) name = 'attachment_${file.id}';
  name = name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
  final path = p.join(dir.path, name);
  await File(path).writeAsBytes(bytes, flush: true);
  return path;
}
