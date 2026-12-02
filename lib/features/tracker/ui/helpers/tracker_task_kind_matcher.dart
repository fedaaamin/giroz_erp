/// Recognises supervisor task checklist items that open a specific screen.
abstract final class TrackerTaskKindMatcher {
  static bool isReplacementTask({required String id, required String title}) {
    final lowerTitle = title.toLowerCase();
    return id.contains('replacement_items') ||
        title.contains('استبدال') ||
        lowerTitle.contains('replacement');
  }

  static bool isReturnTask({required String id, required String title}) {
    final lowerTitle = title.toLowerCase();
    return id.contains('return_items') ||
        title.contains('مرتجع') ||
        title.contains('استرجاع') ||
        lowerTitle.contains('return');
  }
}
