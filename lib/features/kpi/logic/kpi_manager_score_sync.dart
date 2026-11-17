// Pure score <-> percent math for manager KPI scoring.
// API stores a score number; the UI also shows it as percent of weight.

/// Keeps [score] between 0 and [weight].
int clampScoreToWeight(int score, int weight) {
  if (score < 0) return 0;
  if (score > weight) return weight;
  return score;
}

/// Percent (0-100) that [score] represents of [weight].
double percentFromScore(int score, int weight) {
  return (score / weight) * 100;
}

/// Score that matches [percent] of [weight]; percent is clamped to 0-100.
int scoreFromPercent(double percent, int weight) {
  final cappedPercent = percent.clamp(0, 100).toDouble();
  final score = ((cappedPercent / 100) * weight).round();
  return clampScoreToWeight(score, weight);
}

/// Parses user percent input like `85`, `85.5` or `85%`. Null when empty or invalid.
double? parsePercentInput(String raw) {
  final cleaned = raw.trim().replaceAll('%', '').trim();
  if (cleaned.isEmpty) return null;
  return double.tryParse(cleaned);
}

/// Bare number text (no `%`). Whole numbers have no decimals.
String percentText(double? value) {
  if (value == null) return '';
  final decimals = value % 1 == 0 ? 0 : 1;
  return value.toStringAsFixed(decimals);
}

/// Same as [percentText] but with a trailing `%` when not empty.
String percentLabel(double? value) {
  final text = percentText(value);
  if (text.isEmpty) return '';
  return '$text%';
}
