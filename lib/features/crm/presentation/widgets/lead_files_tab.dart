import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_attachment.dart';
import 'package:giroz_erp/features/crm/presentation/services/lead_file_store.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';

class LeadFilesTab extends StatefulWidget {
  const LeadFilesTab({
    super.key,
    required this.lead,
    required this.onSaveAttachments,
  });

  final Lead lead;
  final Future<void> Function(List<LeadAttachment> files) onSaveAttachments;

  @override
  State<LeadFilesTab> createState() => _LeadFilesTabState();
}

class _LeadFilesTabState extends State<LeadFilesTab> {
  final _store = const LeadFileStore();
  late List<LeadAttachment> _files;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _files = List<LeadAttachment>.from(widget.lead.attachments);
  }

  @override
  void didUpdateWidget(covariant LeadFilesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lead.id != widget.lead.id ||
        oldWidget.lead.attachments != widget.lead.attachments) {
      _files = List<LeadAttachment>.from(widget.lead.attachments);
    }
  }

  Future<void> _addAndSave() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    try {
      final picked = await _store.pickAndCopy(leadId: widget.lead.id);
      if (!mounted) return;
      if (picked.isEmpty) {
        setState(() => _busy = false);
        return;
      }
      final next = [..._files, ...picked];
      await widget.onSaveAttachments(next);
      if (!mounted) return;
      setState(() {
        _files = next;
        _busy = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.crmFilesSaved)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${l10n.crmFilePickFailed}: $e')),
        );
    }
  }

  Future<void> _remove(LeadAttachment file) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.crmDeleteFileTitle),
        content: Text(l10n.crmDeleteFileBody(file.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await _store.delete(file);
      final next =
          _files.where((e) => e.id != file.id).toList(growable: false);
      await widget.onSaveAttachments(next);
      if (!mounted) return;
      setState(() {
        _files = next;
        _busy = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.crmFileRemoved)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${l10n.crmFileRemoveFailed}: $e')),
        );
    }
  }

  Future<void> _download(LeadAttachment file) async {
    final l10n = AppLocalizations.of(context);
    try {
      final path = await _store.download(file);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.crmFileDownloaded(path))));
      await OpenFilex.open(path);
    } on StateError catch (e) {
      if (!mounted) return;
      if (e.message == 'cancelled') return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.crmFileMissing)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('${l10n.crmFileMissing}: $e')));
    }
  }

  String _sizeLabel(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  (IconData, Color) _iconFor(LeadAttachment file) {
    switch (file.kind) {
      case LeadAttachmentKind.image:
        return (Icons.image_rounded, AppColors.secondary);
      case LeadAttachmentKind.document:
        final ext = file.name.toLowerCase();
        if (ext.endsWith('.pdf')) {
          return (Icons.picture_as_pdf_rounded, Colors.red);
        }
        return (Icons.description_rounded, const Color(0xFF2563EB));
      case LeadAttachmentKind.other:
        return (Icons.insert_drive_file_rounded, Colors.grey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat('MMM d', 'en');

    return ListView.separated(
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: _files.isEmpty ? 2 : _files.length + 1,
      separatorBuilder: (_, index) =>
          index == 0 ? const SizedBox(height: 12) : const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index == 0) {
          return FilledButton.icon(
            onPressed: _busy ? null : _addAndSave,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.attach_file_rounded, size: 18),
            label: Text(l10n.crmAddFile),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
          );
        }

        if (_files.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Center(
              child: Text(
                l10n.crmNoFiles,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ),
          );
        }

        final file = _files[index - 1];
        final icon = _iconFor(file);
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerLow : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
          child: Row(
            children: [
              Icon(icon.$1, color: icon.$2),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${_sizeLabel(file.sizeBytes)} • ${dateFmt.format(file.addedAt).toUpperCase()}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.crmSaveFiles,
                onPressed: _busy ? null : () => _download(file),
                icon: Icon(Icons.download_rounded, color: scheme.outline),
              ),
              IconButton(
                tooltip: l10n.delete,
                onPressed: _busy ? null : () => _remove(file),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.danger.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
