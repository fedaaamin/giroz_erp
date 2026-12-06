/// Reply nested under a task comment.
class TaskCommentReply {
  const TaskCommentReply({
    required this.id,
    required this.replyText,
    this.userId = '',
    this.userName = '',
    this.createdAt,
    this.commentId = 0,
  });

  final int id;
  final String replyText;
  final String userId;
  final String userName;
  final DateTime? createdAt;
  final int commentId;

  String get displayAuthor {
    if (userName.trim().isNotEmpty) return userName.trim();
    if (userId.trim().isNotEmpty) return userId.trim();
    return '—';
  }

  factory TaskCommentReply.fromJson(Map<String, dynamic> json) {
    return TaskCommentReply(
      id: _asInt(json['Id']),
      replyText: '${json['ReplyText'] ?? ''}'.trim(),
      userId: '${json['UserId'] ?? ''}'.trim(),
      userName: '${json['UserName'] ?? ''}'.trim(),
      createdAt: _asDate(json['CreatedAt']),
      commentId: _asInt(json['CommentId']),
    );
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
    return DateTime.tryParse(text);
  }
}
