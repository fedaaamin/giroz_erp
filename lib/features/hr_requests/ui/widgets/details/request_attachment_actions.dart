import 'package:flutter/material.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

/// View-image + download buttons for an attachment.
class RequestAttachmentActions extends StatelessWidget {
  const RequestAttachmentActions({
    super.key,
    required this.showViewImage,
    required this.canDownload,
    required this.downloading,
    required this.accent,
    required this.onViewImage,
    required this.onDownload,
  });

  final bool showViewImage;
  final bool canDownload;
  final bool downloading;
  final Color accent;
  final VoidCallback onViewImage;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        if (showViewImage)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onViewImage,
              style: OutlinedButton.styleFrom(
                foregroundColor: accent,
                side: BorderSide(color: accent.withValues(alpha: 0.45)),
              ),
              icon: const Icon(Icons.fullscreen_rounded, size: 18),
              label: Text(
                l10n.viewImage,
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ),
        if (showViewImage) const SizedBox(width: 10),
        Expanded(
          child: FilledButton.icon(
            onPressed: canDownload && !downloading ? onDownload : null,
            style: FilledButton.styleFrom(backgroundColor: accent),
            icon: downloading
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
    );
  }
}
