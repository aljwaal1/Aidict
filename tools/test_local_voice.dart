import '../lib/local_voice.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

Map<String, String> voice(
  String name,
  String locale,
  String quality, {
  String network = '0',
  String features = '',
}) => {
  'name': name,
  'locale': locale,
  'quality': quality,
  'network_required': network,
  'features': features,
};

Future<void> main() async {
  final all = [
    voice('English', 'en-US', 'very high'),
    voice('Cloud', 'ar', 'very high', network: '1'),
    voice('Not installed', 'ar', 'very high', features: 'notInstalled'),
    voice('Basic', 'ar-EG', 'normal'),
    voice('Arabic', 'ar', 'high'),
  ];
  final calls = <Object>[];
  var active = true;
  var mode = 'ar';
  var installed = all;
  var accepts = true;
  var cancelWhilePreparing = false;
  Future<LocalVoiceResult> play() => speakWithLocalVoice(
    text: 'فاتورة ١٢٣ و123',
    language: mode,
    availableVoices: () async => installed,
    selectVoice: (entry) async {
      calls.add(entry['name']!);
      return accepts;
    },
    prepare: (rate) async {
      calls.add(rate);
      if (cancelWhilePreparing) active = false;
    },
    speak: (text) async {
      calls.add(text);
      return true;
    },
    isActive: () => active,
  );
  check(await play() == LocalVoiceResult.spoken, 'Arabic voice speaks locally');
  check(
    calls.join('|') == 'Arabic|0.44|فاتورة ١٢٣ و123',
    'Arabic locale and pacing, verbatim text',
  );
  calls.clear();
  mode = 'en';
  check(
    await play() == LocalVoiceResult.spoken,
    'English voice speaks locally',
  );
  check(
    calls.join('|') == 'English|0.5|فاتورة ١٢٣ و123',
    'English default pace unchanged',
  );
  mode = 'ar';
  calls.clear();
  installed = all.take(3).toList();
  check(
    await play() == LocalVoiceResult.unavailable && calls.isEmpty,
    'rejects online/wrong language/uninstalled voices without sending speech',
  );
  installed = all;
  accepts = false;
  check(
    await play() == LocalVoiceResult.unavailable && calls.length == 2,
    'selecting voices fails safely, no speech',
  );
  accepts = true;
  calls.clear();
  cancelWhilePreparing = true;
  check(
    await play() == LocalVoiceResult.cancelled && calls.length == 2,
    'navigation during preparation prevents late speech',
  );
  print(
    'Embedded Arabic/English selection and playback lifecycle verified without a speech service.',
  );
}
