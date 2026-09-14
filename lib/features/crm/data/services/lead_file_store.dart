import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_attachment.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LeadFileStore {
  const LeadFileStore();

  LeadAttachmentKind kindForName(String name) {
    final ext = p.extension(name).toLowerCase();
    const images = {'.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp', '.heic'};
    const docs = {
      '.pdf',
      '.doc',
      '.docx',
      '.xls',
      '.xlsx',
      '.ppt',
      '.pptx',
      '.txt',
      '.csv',
    };
    if (images.contains(ext)) return LeadAttachmentKind.image;
    if (docs.contains(ext)) return LeadAttachmentKind.document;
    return LeadAttachmentKind.other;
  }

  Future<Directory> _leadDir(String leadId) async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(root.path, 'crm_leads', leadId, 'files'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<List<LeadAttachment>> pickAndCopy({required String leadId}) async {
    final files = await FilePicker.pickFiles(
      type: FileType.any,
    );
    if (files.isEmpty) return const [];

    final dir = await _leadDir(leadId);
    final now = DateTime.now();
    final out = <LeadAttachment>[];

    for (final file in files) {
      final safeName = p.basename(
        file.name.trim().isEmpty ? 'file_${now.millisecondsSinceEpoch}' : file.name,
      );
      final stamp = now.millisecondsSinceEpoch + out.length;
      final destPath = p.join(dir.path, '${stamp}_$safeName');
      final dest = File(destPath);

      final srcPath = file.path;
      if (srcPath != null && srcPath.isNotEmpty) {
        await File(srcPath).copy(destPath);
      } else {
        final bytes = await file.readAsBytes();
        if (bytes.isEmpty) continue;
        await dest.writeAsBytes(bytes, flush: true);
      }

      final sizeBytes = (await dest.length()) > 0
          ? await dest.length()
          : await file.length();
      out.add(
        LeadAttachment(
          id: 'att_$stamp',
          name: safeName,
          path: destPath,
          sizeBytes: sizeBytes,
          addedAt: now,
          kind: kindForName(safeName),
        ),
      );
    }
    return out;
  }

  Future<void> delete(LeadAttachment attachment) async {
    final file = File(attachment.path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<String> download(LeadAttachment attachment) async {
    final src = File(attachment.path);
    if (!await src.exists()) throw StateError('missing');

    final bytes = Uint8List.fromList(await src.readAsBytes());
    final savedUri = await FilePicker.saveFile(
      dialogTitle: 'Save file',
      fileName: attachment.name,
      bytes: bytes,
    );
    if (savedUri == null) throw StateError('cancelled');

    final savedPath = _pathFromUri(savedUri);
    final out = File(savedPath);
    if (!await out.exists() || await out.length() == 0) {
      await out.writeAsBytes(bytes, flush: true);
    }
    return savedPath;
  }

  String _pathFromUri(Uri uri) {
    if (uri.scheme == 'file' || uri.scheme.isEmpty) {
      return uri.toFilePath();
    }
    return uri.toString();
  }
}
