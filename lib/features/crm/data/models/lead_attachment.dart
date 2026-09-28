import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

enum LeadAttachmentKind { image, document, other }

class LeadAttachment extends Equatable {
  const LeadAttachment({
    required this.id,
    required this.name,
    required this.path,
    required this.sizeBytes,
    required this.addedAt,
    this.kind = LeadAttachmentKind.other,
  });

  final String id;
  final String name;
  final String path;
  final int sizeBytes;
  final DateTime addedAt;
  final LeadAttachmentKind kind;

  factory LeadAttachment.fromJson(Map<String, dynamic> json) {
    final fileName = jsonText(jsonAt(json, 'FileName'));
    return LeadAttachment(
      id: jsonText(jsonAt(json, 'Id')),
      name: fileName,
      path: jsonText(jsonAt(json, 'FilePath')),
      sizeBytes: jsonInt(jsonAt(json, 'FileSize')),
      addedAt: jsonDate(jsonAt(json, 'CreatedAtUtc')) ?? DateTime.now(),
      kind: _kind(fileName),
    );
  }

  LeadAttachment copyWith({
    String? id,
    String? name,
    String? path,
    int? sizeBytes,
    DateTime? addedAt,
    LeadAttachmentKind? kind,
  }) {
    return LeadAttachment(
      id: id ?? this.id,
      name: name ?? this.name,
      path: path ?? this.path,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      addedAt: addedAt ?? this.addedAt,
      kind: kind ?? this.kind,
    );
  }

  @override
  List<Object?> get props => [id, name, path, sizeBytes, addedAt, kind];
}

LeadAttachmentKind _kind(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.png') ||
      lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.webp')) {
    return LeadAttachmentKind.image;
  }
  if (lower.endsWith('.pdf') ||
      lower.endsWith('.doc') ||
      lower.endsWith('.docx')) {
    return LeadAttachmentKind.document;
  }
  return LeadAttachmentKind.other;
}
