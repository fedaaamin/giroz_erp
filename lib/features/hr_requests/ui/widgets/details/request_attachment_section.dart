import 'dart:io';

import 'package:flutter/material.dart';
import 'package:giroz_erp/core/constants/api_config.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/networking/api_client.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_fullscreen_image_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

String? resolveRequestAttachmentUrl(String? raw) {
  final u = (raw ?? '').trim();
  if (u.isEmpty) return null;
  if (u.startsWith('http://') || u.startsWith('https://')) return u;
  final base = ApiConfig.baseUrl;
  if (u.startsWith('/')) {
    return base.endsWith('/')
        ? '${base.substring(0, base.length - 1)}$u'
        : '$base$u';
  }
  return base.endsWith('/') ? '$base$u' : '$base/$u';
}

bool isImageAttachment(String? url, String? fileName) {
  final name = (fileName ?? '').toLowerCase();
  final path = (url ?? '').toLowerCase();
  const exts = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp', '.heic'];
  bool match(String s) => exts.any((e) => s.contains(e));
  return match(name) || match(path);
}

class RequestAttachmentSection extends StatefulWidget {
  const RequestAttachmentSection({
    super.key,
    required this.url,
    required this.fileName,
    this.requestId,
    this.compact = false,
    this.accent,
  });

  final String? url;
  final String fileName;
  final int? requestId;
  final bool compact;
  final Color? accent;

  @override
  State<RequestAttachmentSection> createState() =>
      _RequestAttachmentSectionState();
}

class _RequestAttachmentSectionState extends State<RequestAttachmentSection> {
  bool _downloading = false;

  Map<String, String> get _authHeaders {
    final token = sl<ApiClient>().tokenStorage.accessToken;
    if (token == null || token.isEmpty) return const {};
    return {'Authorization': 'Bearer $token'};
  }

  Future<void> _download() async {
    final url = widget.url;
    if (url == null || url.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _downloading = true);
    try {
      final root = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(root.path, 'hr_request_attachments'));
      if (!await dir.exists()) await dir.create(recursive: true);

      var name = widget.fileName.trim();
      if (name.isEmpty) {
        name = 'request_${widget.requestId ?? 'file'}';
      }
      name = name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final path = p.join(dir.path, name);

      await sl<ApiClient>().dio.download(url, path);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.attachmentDownloaded)));
      await OpenFilex.open(path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.downloadFailed('$e'))));
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  void _openFullscreen(String url) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RequestFullscreenImagePage(
          url: url,
          headers: _authHeaders,
          title: widget.fileName,
          onDownload: _download,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final url = widget.url;
    final showImage = url != null && isImageAttachment(url, widget.fileName);
    final accent = widget.accent ?? AppColors.secondary;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.compact) ...[
          Text(
            l10n.attachments,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: isDark ? scheme.onSurface : AppColors.secondary,
            ),
          ),
          const SizedBox(height: 10),
        ],
        Text(
          widget.fileName,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: scheme.onSurface,
          ),
        ),
        if (showImage) ...[
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _openFullscreen(url),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Image.network(
                  url,
                  headers: _authHeaders,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      color: scheme.surfaceContainerHighest,
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    );
                  },
                  errorBuilder: (_, error, stackTrace) => Container(
                    color: scheme.surfaceContainerHighest,
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.broken_image_outlined,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.imageLoadFailed,
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            if (showImage)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openFullscreen(url),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: accent,
                    side: BorderSide(color: accent.withValues(alpha: 0.45)),
                  ),
                  icon: const Icon(Icons.fullscreen_rounded, size: 18),
                  label: Text(l10n.viewImage,
                  style:
                    const TextStyle(
                      fontSize: 11,

                    ),),
                ),
              ),
            if (showImage) const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: url == null || _downloading ? null : _download,
                style: FilledButton.styleFrom(backgroundColor: accent),
                icon: _downloading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.download_rounded, size: 15),
                label: Text(
                  l10n.downloadAttachment,
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    if (widget.compact) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark
              ? accent.withValues(alpha: 0.12)
              : accent.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(14),
        ),
        child: content,
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: content,
    );
  }
}
