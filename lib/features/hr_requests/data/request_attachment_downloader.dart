import 'dart:io';

import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Resolves attachment URLs and downloads files with the auth token.
class RequestAttachmentDownloader {
  const RequestAttachmentDownloader(this._client);

  final ApiClient _client;

  static const _imageExtensions = [
    '.jpg',
    '.jpeg',
    '.png',
    '.gif',
    '.webp',
    '.bmp',
    '.heic',
  ];

  /// Turns a relative API path into a full URL.
  static String? resolveUrl(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final base = ApiConfig.baseUrl;
    final baseWithoutSlash =
        base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$baseWithoutSlash$path';
  }

  static bool isImage(String? url, String? fileName) {
    final name = (fileName ?? '').toLowerCase();
    final path = (url ?? '').toLowerCase();
    bool hasImageExtension(String text) =>
        _imageExtensions.any((extension) => text.contains(extension));
    return hasImageExtension(name) || hasImageExtension(path);
  }

  Map<String, String> get authHeaders {
    final token = _client.tokenStorage.accessToken;
    if (token == null || token.isEmpty) return const {};
    return {'Authorization': 'Bearer $token'};
  }

  /// Saves file under app documents. Returns saved file path.
  Future<String> download({
    required String url,
    required String fileName,
    int? requestId,
  }) async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(root.path, 'hr_request_attachments'));
    if (!await directory.exists()) await directory.create(recursive: true);

    final savePath = p.join(
      directory.path,
      _safeFileName(fileName, requestId),
    );
    await _client.dio.download(url, savePath);
    return savePath;
  }

  String _safeFileName(String fileName, int? requestId) {
    final trimmed = fileName.trim();
    final name = trimmed.isEmpty ? 'request_${requestId ?? 'file'}' : trimmed;
    return name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
  }
}
