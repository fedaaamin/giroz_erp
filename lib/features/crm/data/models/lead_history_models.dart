import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/lead_attachment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage_history.dart';

/// `GET /api/leads/history` row - `CustomerLeadHistoryDto`.
class LeadHistoryRowDto {
  const LeadHistoryRowDto({
    required this.id,
    required this.userName,
    required this.movedAt,
    required this.previousDisplayStatus,
    required this.currentDisplayStatus,
    required this.comment,
  });

  final String id;
  final String userName;
  final DateTime movedAt;
  final String previousDisplayStatus;
  final String currentDisplayStatus;
  final String comment;

  factory LeadHistoryRowDto.fromJson(Map<String, dynamic> json) {
    return LeadHistoryRowDto(
      id: jsonText(jsonAt(json, 'Id')),
      userName: jsonText(
        jsonAt(json, 'UserName') ?? jsonAt(json, 'CreatedByUser'),
      ),
      movedAt: jsonDate(
            jsonAt(json, 'CreatedAtUtc') ?? jsonAt(json, 'CreatedAt'),
          ) ??
          DateTime.now(),
      previousDisplayStatus: jsonText(jsonAt(json, 'PreviousDisplayStatus')),
      currentDisplayStatus: jsonText(jsonAt(json, 'CurrentDisplayStatus')),
      comment: jsonText(jsonAt(json, 'Comment')),
    );
  }

  LeadStageHistoryEntry toEntity() {
    return LeadStageHistoryEntry(
      id: id,
      from: LeadStage.fromPersisted(previousDisplayStatus) ?? LeadStage.lead,
      to: LeadStage.fromPersisted(currentDisplayStatus) ?? LeadStage.lead,
      movedBy: userName.isEmpty ? 'Admin' : userName,
      movedAt: movedAt,
      fromLabel: previousDisplayStatus,
      toLabel: currentDisplayStatus,
      notes: comment.isEmpty ? const [] : [comment],
    );
  }
}

/// `GET /api/leads/comments/{HistoryLineId}` item - `LeadStageCommentDto`.
class LeadCommentDto {
  const LeadCommentDto({
    required this.id,
    required this.commentText,
    required this.userName,
    required this.createdAt,
    required this.attachments,
  });

  final String id;
  final String commentText;
  final String userName;
  final DateTime? createdAt;
  final List<LeadCommentFileDto> attachments;

  factory LeadCommentDto.fromJson(Map<String, dynamic> json) {
    return LeadCommentDto(
      id: jsonText(jsonAt(json, 'Id')),
      commentText: jsonText(jsonAt(json, 'CommentText')),
      userName: jsonText(jsonAt(json, 'UserName')),
      createdAt: jsonDate(jsonAt(json, 'CreatedAtUtc')),
      attachments: jsonMaps(jsonAt(json, 'Attachments'))
          .map(LeadCommentFileDto.fromJson)
          .toList(),
    );
  }
}

class LeadCommentFileDto {
  const LeadCommentFileDto({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.fileSize,
    required this.createdAt,
  });

  final String id;
  final String fileName;
  final String filePath;
  final int fileSize;
  final DateTime? createdAt;

  factory LeadCommentFileDto.fromJson(Map<String, dynamic> json) {
    return LeadCommentFileDto(
      id: jsonText(jsonAt(json, 'Id')),
      fileName: jsonText(jsonAt(json, 'FileName')),
      filePath: jsonText(jsonAt(json, 'FilePath')),
      fileSize: jsonInt(jsonAt(json, 'FileSize')),
      createdAt: jsonDate(jsonAt(json, 'CreatedAtUtc')),
    );
  }

  LeadAttachment toEntity() {
    return LeadAttachment(
      id: id,
      name: fileName,
      path: filePath,
      sizeBytes: fileSize,
      addedAt: createdAt ?? DateTime.now(),
      kind: _kind(fileName),
    );
  }
}

class LeadMoveComments {
  const LeadMoveComments({
    this.notes = const [],
    this.files = const [],
  });

  final List<String> notes;
  final List<LeadAttachment> files;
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
