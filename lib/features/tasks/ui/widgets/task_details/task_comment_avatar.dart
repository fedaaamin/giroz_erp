import 'package:flutter/material.dart';

class TaskCommentAvatar extends StatelessWidget {
  const TaskCommentAvatar({
    super.key,
    required this.name,
    this.size = 40,
  });

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final letter = _initial(name);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark
            ? const Color(0xFF5B4B7A)
            : const Color(0xFFB39DDB),
      ),
      child: Text(
        letter,
        style: TextStyle(
          fontSize: size * 0.4,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  static String _initial(String raw) {
    final text = raw.trim();
    if (text.isEmpty || text == '—') return '?';
    return text.substring(0, 1).toUpperCase();
  }
}
