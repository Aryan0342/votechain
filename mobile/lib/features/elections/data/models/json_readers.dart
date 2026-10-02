/// Lenient JSON field readers shared by election DTOs.
library;

/// Reads a Mongo `_id` (falls back to `id`).
String readId(Map<String, dynamic> json, [String key = '_id']) {
  final value = json[key] ?? json['id'];
  return value == null ? '' : value.toString();
}

/// Returns a trimmed non-empty string, or null.
String? readString(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

/// Parses an ISO-8601 date; unknown values map to the Unix epoch (UTC).
DateTime readDate(Object? value) {
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
}

int readInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

double readDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}
