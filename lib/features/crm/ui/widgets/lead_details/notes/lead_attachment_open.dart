import 'dart:io';

import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_attachment.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_fullscreen_image_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

String? leadAttachmentUrl(String path) {
  final raw = path.trim();
  if (raw.isEmpty) return null;
  if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
  final base = sl<ApiClient>().dio.options.baseUrl;
  if (raw.startsWith('/')) {
    final root = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    return '$root$raw';
  }
  return base.endsWith('/') ? '$base$raw' : '$base/$raw';
}

Map<String, String> leadAttachmentHeaders() {
  final storage = sl<ApiClient>().tokenStorage;
  final headers = <String, String>{};
  final token = storage.accessToken;
  if (token != null && token.isNotEmpty) {
    headers['Authorization'] = 'Bearer $token';
  }
  final companyId = storage.companyId;
  if (companyId != null && companyId.isNotEmpty) {
    headers['CompanyId'] = companyId;
  }
  return headers;
}

Future<void> openLeadAttachment(
  BuildContext context,
  LeadAttachment file,
) async {
  final url = leadAttachmentUrl(file.path);
  if (url == null || !context.mounted) return;
  if (_isImage(file)) {
    await _openImage(context, file, url);
    return;
  }
  await _downloadAndOpen(context, file, url);
}

bool _isImage(LeadAttachment file) {
  if (file.kind == LeadAttachmentKind.image) return true;
  return file.path.toLowerCase().contains('isimage=true');
}

Future<void> _openImage(BuildContext context, LeadAttachment file, String url) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => RequestFullscreenImagePage(
        url: url,
        headers: leadAttachmentHeaders(),
        title: file.name,
        onDownload: () => _downloadAndOpen(context, file, url),
      ),
    ),
  );
}

Future<void> _downloadAndOpen(
  BuildContext context,
  LeadAttachment file,
  String url,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    final path = await _saveAttachment(file, url);
    if (!context.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.attachmentDownloaded)));
    await OpenFilex.open(path);
  } catch (error) {
    if (!context.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.downloadFailed('$error'))));
  }
}

Future<String> _saveAttachment(LeadAttachment file, String url) async {
  final root = await getApplicationDocumentsDirectory();
  final dir = Directory(p.join(root.path, 'lead_comment_attachments'));
  if (!await dir.exists()) await dir.create(recursive: true);
  final path = p.join(dir.path, _safeFileName(file));
  await sl<ApiClient>().dio.download(url, path);
  return path;
}

String _safeFileName(LeadAttachment file) {
  var name = file.name.trim();
  if (name.isEmpty) name = 'attachment_${file.id}';
  return name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
}
