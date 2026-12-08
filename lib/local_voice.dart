enum LocalVoiceResult { spoken, unavailable, cancelled }

int _quality(Object? value) => switch (value) {
  'very high' => 5,
  'high' => 4,
  'normal' => 3,
  'low' => 2,
  'very low' => 1,
  _ => 0,
};

/// Selects only Android TTS voices explicitly reported as embedded and installed.
Future<LocalVoiceResult> speakWithLocalVoice({
  required String text,
  required String language,
  required Future<Object?> Function() availableVoices,
  required Future<bool> Function(Map<String, String>) selectVoice,
  required Future<void> Function(double) prepare,
  required Future<bool> Function(String) speak,
  required bool Function() isActive,
}) async {
  if (!isActive()) return LocalVoiceResult.cancelled;
  if (text.trim().isEmpty || (language != 'ar' && language != 'en')) {
    return LocalVoiceResult.unavailable;
  }
  final voices = await availableVoices();
  if (!isActive()) return LocalVoiceResult.cancelled;
  if (voices is! List) return LocalVoiceResult.unavailable;
  final candidates =
      voices.whereType<Map>().where((entry) {
        final name = entry['name'];
        final locale = entry['locale'];
        final features = entry['features'];
        return name is String &&
            name.isNotEmpty &&
            locale is String &&
            locale.toLowerCase().split('-').first == language &&
            entry['network_required'] == '0' &&
            features is String &&
            !features.split('\t').contains('notInstalled');
      }).toList()..sort((a, b) {
        final quality = _quality(b['quality'])
            .compareTo(_quality(a['quality']));
        if (quality != 0) return quality;
        final preferred = language == 'ar' ? 'ar' : 'en-US';
        final preferredA = a['locale'] == preferred ? 1 : 0;
        final preferredB = b['locale'] == preferred ? 1 : 0;
        final preference = preferredB.compareTo(preferredA);
        if (preference != 0) return preference;
        return (a['name'] as String).compareTo(b['name'] as String);
      });
  for (final candidate in candidates) {
    final selected = await selectVoice({
      'name': candidate['name'] as String,
      'locale': candidate['locale'] as String,
    });
    if (!isActive()) return LocalVoiceResult.cancelled;
    if (!selected) continue;
    await prepare(language == 'ar' ? 0.44 : 0.5);
    if (!isActive()) return LocalVoiceResult.cancelled;
    final accepted = await speak(text);
    if (!isActive()) return LocalVoiceResult.cancelled;
    return accepted ? LocalVoiceResult.spoken : LocalVoiceResult.unavailable;
  }
  return LocalVoiceResult.unavailable;
}
