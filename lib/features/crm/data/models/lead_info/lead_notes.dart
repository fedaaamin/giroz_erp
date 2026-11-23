abstract final class LeadNotes {
  static List<String> parse(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return const [];
    return text
        .split('\n\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
  }

  static String? serialize(List<String> notes) {
    final trimmed = notes
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
    if (trimmed.isEmpty) return null;
    return trimmed.join('\n\n');
  }

  static String preview(String note, {int maxLength = 60}) {
    final body = bodyText(note);
    if (body.length <= maxLength) return body;
    return '${body.substring(0, maxLength).trim()}…';
  }

  static String? timestamp(String note) {
    final match = RegExp(r'^\[([^\]]+)\]').firstMatch(note.trim());
    return match?.group(1);
  }

  static String bodyText(String note) {
    final trimmed = note.trim();
    final match = RegExp(
      r'^\[[^\]]+\]\s*(.*)$',
      dotAll: true,
    ).firstMatch(trimmed);
    if (match != null) {
      final body = match.group(1)?.trim() ?? '';
      return body.isEmpty ? trimmed : body;
    }
    return trimmed;
  }
}
