import '../lib/translation_policy.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

Future<void> main() async {
  final original = TranslationRequest(
    text: '  مرحبا  ',
    source: 'ar',
    target: 'en',
    offline: true,
  );
  check(
    original.matches(text: 'مرحبا', source: 'ar', target: 'en', offline: true),
    'ignores surrounding whitespace',
  );
  check(
    !original.matches(text: 'جديد', source: 'ar', target: 'en', offline: true),
    'rejects an obsolete response after editing',
  );
  check(
    !original.matches(text: 'مرحبا', source: 'en', target: 'ar', offline: true),
    'rejects an obsolete response after swapping',
  );
  check(
    !original.matches(
      text: 'مرحبا',
      source: 'ar',
      target: 'en',
      offline: false,
    ),
    'rejects an obsolete response after mode changes',
  );
  check(
    original.historyEntry('Hello') == 'ar → en | مرحبا | Hello',
    'the saved result uses the submitted pair and text',
  );
  var onlineCalls = 0;
  Future<String> online(TranslationRequest request) async {
    onlineCalls++;
    return request.text;
  }

  Future<String> offline(TranslationRequest request) async {
    throw StateError('models not installed');
  }

  try {
    await original.dispatch(useOffline: offline, useOnline: online);
    throw Exception('offline failure hidden');
  } on StateError catch (e) {
    check(e.message == 'models not installed', 'offline failure surfaces');
  }
  check(onlineCalls == 0, 'no fallback after offline failure');

  final onlineRequest = TranslationRequest(
    text: 'Text',
    source: 'en',
    target: 'sv',
    offline: false,
  );
  check(
    await onlineRequest.dispatch(useOffline: offline, useOnline: online) ==
        'Text',
    'explicit online mode routes the captured request',
  );
  check(onlineCalls == 1, 'online mode explicitly calls transport once');
  print(
    'Offline-only route, request snapshots and stale-result checks passed.',
  );
}
