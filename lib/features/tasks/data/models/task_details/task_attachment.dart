class TaskAttachment {
  const TaskAttachment({
    required this.id,
    required this.fileName,
    this.filePath = '',
    this.fullFilePath = '',
    this.uploadedBy = '',
    this.uploadedAt,
  });

  final int id;
  final String fileName;
  final String filePath;
  final String fullFilePath;
  final String uploadedBy;
  final DateTime? uploadedAt;

  String get displayName {
    final name = fileName.trim();
    if (name.isNotEmpty) return name;
    final path = preferredPath;
    if (path.isEmpty) return '';
    final parts = path.split('/');
    return parts.isEmpty ? path : parts.last;
  }

  String get preferredPath {
    final full = fullFilePath.trim();
    if (full.isNotEmpty) return full;
    return filePath.trim();
  }

  factory TaskAttachment.fromJson(Map<String, dynamic> json) {
    return TaskAttachment(
      id: _asInt(json['Id']),
      fileName: '${json['FileName'] ?? ''}'.trim(),
      filePath: '${json['FilePath'] ?? ''}'.trim(),
      fullFilePath: '${json['FullFilePath'] ?? ''}'.trim(),
      uploadedBy: '${json['UploadedBy'] ?? ''}'.trim(),
      uploadedAt: DateTime.tryParse('${json['UploadedAt'] ?? ''}'),
    );
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
