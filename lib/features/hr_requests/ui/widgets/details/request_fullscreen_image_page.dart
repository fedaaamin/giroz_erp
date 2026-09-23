import 'package:flutter/material.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

class RequestFullscreenImagePage extends StatelessWidget {
  const RequestFullscreenImagePage({
    super.key,
    required this.url,
    required this.headers,
    required this.title,
    required this.onDownload,
  });

  final String url;
  final Map<String, String> headers;
  final String title;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: AppLocalizations.of(context).downloadAttachment,
            onPressed: onDownload,
            icon: const Icon(Icons.download_rounded),
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 4,
          child: Image.network(
            url,
            headers: headers,
            fit: BoxFit.contain,
            errorBuilder: (_, error, stackTrace) => const Icon(
              Icons.broken_image_outlined,
              color: Colors.white54,
              size: 64,
            ),
          ),
        ),
      ),
    );
  }
}
