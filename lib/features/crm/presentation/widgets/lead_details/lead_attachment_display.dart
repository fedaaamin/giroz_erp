import 'package:flutter/material.dart';
import 'package:giroz_erp/core/theme/app_colors.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_attachment.dart';

String leadAttachmentSizeLabel(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

(IconData, Color) leadAttachmentIconFor(LeadAttachment file) {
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
