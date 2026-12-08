class TranslationPolicy {
  static bool allowsOfflinePair(String source, String target) {
    return (source == 'ar' && target == 'en') ||
        (source == 'en' && target == 'ar');
  }
}

/// The input and routing parameters used for a single translation.
class TranslationRequest {
  TranslationRequest({
    required String text,
    required this.source,
    required this.target,
    required this.offline,
  }) : text = text.trim();

  final String text;
  final String source;
  final String target;
  final bool offline;

  bool matches({
    required String text,
    required String source,
    required String target,
    required bool offline,
  }) =>
      this.text == text.trim() &&
      this.source == source &&
      this.target == target &&
      this.offline == offline;

  Future<String> dispatch({
    required Future<String> Function(TranslationRequest) useOffline,
    required Future<String> Function(TranslationRequest) useOnline,
  }) => offline ? useOffline(this) : useOnline(this);

  String historyEntry(String translation) =>
      '$source → $target | $text | $translation';
}
