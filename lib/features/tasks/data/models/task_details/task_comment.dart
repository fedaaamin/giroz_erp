import 'package:giroz_erp/features/tasks/data/models/task_details/task_comment_reply.dart';

/// Single comment from `GET /api/tasks/{id}/comments`.
class TaskComment {
  const TaskComment({
    required this.id,
    required this.commentText,
    this.userId = '',
    this.userName = '',
    this.createdAt,
    this.taskActivityLogId = 0,
    this.replies = const [],
  });

  final int id;
  final String commentText;
  final String userId;
  final String userName;
  final DateTime? createdAt;
  final int taskActivityLogId;
  final List<TaskCommentReply> replies;

  String get displayAuthor {
    if (userName.trim().isNotEmpty) return userName.trim();
    if (userId.trim().isNotEmpty) return userId.trim();
    return '—';
  }

  factory TaskComment.fromJson(Map<String, dynamic> json) {
    return TaskComment(
      id: _asInt(json['Id']),
      commentText: '${json['CommentText'] ?? ''}'.trim(),
      userId: '${json['UserId'] ?? ''}'.trim(),
      userName: '${json['UserName'] ?? ''}'.trim(),
      createdAt: _asDate(json['CreatedAt']),
      taskActivityLogId: _asInt(json['TaskActivityLogId']),
      replies: _replies(json['Replies']),
    );
  }

  static List<TaskCommentReply> _replies(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is Map)
          TaskCommentReply.fromJson(Map<String, dynamic>.from(entry)),
    ];
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime? _asDate(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    final iso = DateTime.tryParse(text);
    if (iso != null) return iso;
    // API sample: "11/28/2026 2:24:39 PM"
    final parts = text.split(RegExp(r'\s+'));
    if (parts.length < 2) return null;
    final dateParts = parts[0].split('/');
    if (dateParts.length != 3) return null;
    final month = int.tryParse(dateParts[0]);
    final day = int.tryParse(dateParts[1]);
    final year = int.tryParse(dateParts[2]);
    if (month == null || day == null || year == null) return null;

    var hour = 0;
    var minute = 0;
    var second = 0;
    final timeParts = parts[1].split(':');
    if (timeParts.isNotEmpty) hour = int.tryParse(timeParts[0]) ?? 0;
    if (timeParts.length > 1) minute = int.tryParse(timeParts[1]) ?? 0;
    if (timeParts.length > 2) second = int.tryParse(timeParts[2]) ?? 0;

    final meridian = parts.length > 2 ? parts[2].toUpperCase() : '';
    if (meridian == 'PM' && hour < 12) hour += 12;
    if (meridian == 'AM' && hour == 12) hour = 0;

    return DateTime(year, month, day, hour, minute, second);
  }
}
