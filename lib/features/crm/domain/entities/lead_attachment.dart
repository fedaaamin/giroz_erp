import 'package:equatable/equatable.dart';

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
