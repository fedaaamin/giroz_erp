/// Shared assignee names for the tasks module (display + picker).
abstract final class TaskAssignees {
  static const names = [
    'Ahmed Hassan',
    'Yara Ali',
    'Sara Johnson',
    'Michael Chen',
    'Amira Rashid',
    'Dana Mahmoud',
  ];

  static const defaults = ['Ahmed Hassan', 'Yara Ali'];

  static String initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final word = parts.first;
      return word.length >= 2
          ? word.substring(0, 2).toUpperCase()
          : word.toUpperCase();
    }
    return parts
        .take(2)
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase())
        .join();
  }
}
