/// Official swagger key (`Id`) plus camelCase (`id`).
Object? jsonAt(Map<String, dynamic> json, String key) {
  if (json.containsKey(key)) return json[key];
  if (key.isEmpty) return null;
  final camel = '${key[0].toLowerCase()}${key.substring(1)}';
  if (json.containsKey(camel)) return json[camel];
  return null;
}

Map<String, dynamic>? jsonMap(Object? raw) {
  if (raw is! Map) return null;
  return Map<String, dynamic>.from(raw);
}

List<Map<String, dynamic>> jsonMaps(Object? raw) {
  Object? payload = raw;
  if (payload is Map) {
    final map = Map<String, dynamic>.from(payload);
    payload =
        jsonAt(map, 'Items') ??
        jsonAt(map, 'Data') ??
        jsonAt(map, 'Result') ??
        payload;
  }
  if (payload is! List) return const [];
  return [
    for (final item in payload)
      if (item is Map) Map<String, dynamic>.from(item),
  ];
}

String jsonText(Object? raw) => raw?.toString().trim() ?? '';

int jsonInt(Object? raw) {
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  return int.tryParse(raw?.toString() ?? '') ?? 0;
}

double jsonNumber(Object? raw) {
  if (raw is num) return raw.toDouble();
  return double.tryParse(raw?.toString() ?? '') ?? 0;
}

bool jsonFlag(Object? raw) {
  if (raw is bool) return raw;
  final text = raw?.toString().toLowerCase();
  return text == 'true' || text == '1';
}

DateTime? jsonDate(Object? raw) {
  final text = jsonText(raw);
  if (text.isEmpty) return null;
  return DateTime.tryParse(text);
}
