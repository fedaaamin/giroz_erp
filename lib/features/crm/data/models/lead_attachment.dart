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
    this.fileType = '',
    this.createdByUser = '',
    this.createdAtLabel = '',
  });

  final String id;
  final String name;
  final String path;
  final int sizeBytes;
  final DateTime addedAt;
  final LeadAttachmentKind kind;
  final String fileType;
  final String createdByUser;
  final String createdAtLabel;

  factory LeadAttachment.fromJson(Map<String, dynamic> json) {
    final fileName = jsonText(jsonAt(json, 'FileName'));
    final fileType = jsonText(jsonAt(json, 'FileType'));
    return LeadAttachment(
      id: jsonText(jsonAt(json, 'Id')),
      name: fileName,
      path: jsonText(jsonAt(json, 'FilePath')),
      sizeBytes: jsonInt(jsonAt(json, 'FileSize')),
      addedAt: jsonDate(jsonAt(json, 'CreatedAtUtc')) ?? DateTime.now(),
      kind: _kind(fileName, fileType),
      fileType: fileType,
      createdByUser: jsonText(jsonAt(json, 'CreatedByUser')),
      createdAtLabel: jsonText(jsonAt(json, 'CreatedAtString')),
    );
  }

  LeadAttachment copyWith({
    String? id,
    String? name,
    String? path,
    int? sizeBytes,
    DateTime? addedAt,
    LeadAttachmentKind? kind,
    String? fileType,
    String? createdByUser,
    String? createdAtLabel,
  }) {
    return LeadAttachment(
      id: id ?? this.id,
      name: name ?? this.name,
      path: path ?? this.path,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      addedAt: addedAt ?? this.addedAt,
      kind: kind ?? this.kind,
      fileType: fileType ?? this.fileType,
      createdByUser: createdByUser ?? this.createdByUser,
      createdAtLabel: createdAtLabel ?? this.createdAtLabel,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        path,
        sizeBytes,
        addedAt,
        kind,
        fileType,
        createdByUser,
        createdAtLabel,
      ];
}

LeadAttachmentKind _kind(String name, String fileType) {
  if (fileType.toLowerCase().startsWith('image/')) {
    return LeadAttachmentKind.image;
  }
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
