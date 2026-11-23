import 'package:flutter/material.dart';
import 'package:giroz_erp/core/di/injection_container.dart';
import 'package:giroz_erp/core/themes/app_colors.dart';
import 'package:giroz_erp/features/hr_requests/data/repos/hr_requests_repository.dart';
import 'package:giroz_erp/features/hr_requests/data/request_attachment_downloader.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_attachment_actions.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_attachment_preview.dart';
import 'package:giroz_erp/features/hr_requests/ui/widgets/details/request_fullscreen_image_page.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:open_filex/open_filex.dart';

class RequestAttachmentSection extends StatefulWidget {
  const RequestAttachmentSection({
    super.key,
    required this.url,
    required this.fileName,
    this.requestId,
    this.compact = false,
    this.accent,
  });

  /// Already resolved full URL.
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
  final RequestAttachmentDownloader _downloader =
      sl<HrRequestsRepository>().attachments;
  bool _downloading = false;

  Future<void> _download() async {
    final url = widget.url;
    if (url == null || url.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _downloading = true);
    try {
      final path = await _downloader.download(
        url: url,
        fileName: widget.fileName,
        requestId: widget.requestId,
      );
      if (!mounted) return;
      _showMessage(l10n.attachmentDownloaded);
      await OpenFilex.open(path);
    } catch (e) {
      if (!mounted) return;
      _showMessage(l10n.downloadFailed('$e'));
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openFullscreen(String url) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RequestFullscreenImagePage(
          url: url,
          headers: _downloader.authHeaders,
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
    final showImage =
        url != null &&
        RequestAttachmentDownloader.isImage(url, widget.fileName);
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
          RequestAttachmentPreview(
            url: url,
            headers: _downloader.authHeaders,
            onTap: () => _openFullscreen(url),
          ),
        ],
        const SizedBox(height: 12),
        RequestAttachmentActions(
          showViewImage: showImage,
          canDownload: url != null,
          downloading: _downloading,
          accent: accent,
          onViewImage: () => _openFullscreen(url!),
          onDownload: _download,
        ),
      ],
    );

    if (widget.compact) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: isDark ? 0.12 : 0.07),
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
