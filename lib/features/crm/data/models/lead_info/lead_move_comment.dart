import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_attachment.dart';

/// One row from `GET /api/leads/comments/{id}`.
class LeadMoveComment extends Equatable {
  const LeadMoveComment({
    required this.id,
    required this.text,
    required this.userName,
    required this.createdAt,
    required this.createdAtLabel,
    required this.historyId,
    this.attachments = const [],
  });

  final String id;
  final String text;
  final String userName;
  final DateTime createdAt;
  final String createdAtLabel;
  final String historyId;
  final List<LeadAttachment> attachments;

  factory LeadMoveComment.fromJson(Map<String, dynamic> json) {
    return LeadMoveComment(
      id: jsonText(jsonAt(json, 'Id')),
      text: jsonText(jsonAt(json, 'CommentText')),
      userName: jsonText(jsonAt(json, 'UserName')),
      createdAt: jsonDate(jsonAt(json, 'CreatedAtUtc')) ?? DateTime.now(),
      createdAtLabel: jsonText(jsonAt(json, 'CreatedAtString')),
      historyId: jsonText(jsonAt(json, 'CustomerLeadHistoryId')),
      attachments: [
        for (final file in jsonMaps(jsonAt(json, 'Attachments')))
          LeadAttachment.fromJson(file),
      ],
    );
  }

  @override
  List<Object?> get props => [
        id,
        text,
        userName,
        createdAt,
        createdAtLabel,
        historyId,
        attachments,
      ];
}
