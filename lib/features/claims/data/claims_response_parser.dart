import 'dart:convert';

/// Flattens raw User/Claims body: one JSON array or concatenated arrays.
Set<String> parseUserClaimCodes(String rawBody) {
  final body = rawBody.trim();
  if (body.isEmpty) return const {};

  final codes = <String>{};
  var cursor = 0;
  while (cursor < body.length) {
    while (cursor < body.length && body[cursor].trim().isEmpty) {
      cursor++;
    }
    if (cursor >= body.length) break;
    if (body[cursor] != '[') break;

    final end = _findMatchingArrayEnd(body, cursor);
    if (end < 0) break;

    final chunk = body.substring(cursor, end + 1);
    _addCodesFromJsonArray(chunk, codes);
    cursor = end + 1;
  }

  if (codes.isEmpty) {
    _addCodesFromJsonArray(body, codes);
  }
  return codes;
}

int _findMatchingArrayEnd(String body, int openIndex) {
  var depth = 0;
  var inString = false;
  var escape = false;
  for (var i = openIndex; i < body.length; i++) {
    final char = body[i];
    if (inString) {
      if (escape) {
        escape = false;
        continue;
      }
      if (char == '\\') {
        escape = true;
        continue;
      }
      if (char == '"') inString = false;
      continue;
    }
    if (char == '"') {
      inString = true;
      continue;
    }
    if (char == '[') depth++;
    if (char == ']') {
      depth--;
      if (depth == 0) return i;
    }
  }
  return -1;
}

void _addCodesFromJsonArray(String jsonText, Set<String> codes) {
  try {
    final decoded = jsonDecode(jsonText);
    _collectStrings(decoded, codes);
  } catch (_) {}
}

void _collectStrings(Object? value, Set<String> codes) {
  if (value is String) {
    final code = value.trim();
    if (code.isNotEmpty) codes.add(code);
    return;
  }
  if (value is List) {
    for (final item in value) {
      _collectStrings(item, codes);
    }
  }
}
