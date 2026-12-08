import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

import 'local_voice.dart';

/// Voice capture follows device speech service availability; offline recognition
/// is not guaranteed, and no recording is stored by this screen.
class VoiceConversationPage extends StatefulWidget {
  final Future<String> Function(String text, String source, String target) translate;
  const VoiceConversationPage({super.key, required this.translate});
  @override State<VoiceConversationPage> createState() => _VoiceConversationPageState();
}

class _VoiceConversationPageState extends State<VoiceConversationPage> {
  final stt.SpeechToText speech = stt.SpeechToText();
  final FlutterTts tts = FlutterTts();
  bool busy = false;
  bool listening = false;
  String recognized = '';
  String translated = '';
  String message = '';
  String source = 'ar';
  String get target => source == 'ar' ? 'en' : 'ar';

  Future<void> capture(String language) async {
    if (busy) return;
    if (listening) {
      await speech.stop();
      if (mounted) setState(() => listening = false);
      return;
    }
    setState(() { source = language; recognized = ''; translated = ''; message = ''; busy = true; });
    try {
      final ready = await speech.initialize(onError: (error) {
        if (mounted) setState(() { message = error.errorMsg; listening = false; });
      });
      if (!ready) throw StateError('خدمة التعرف على الصوت غير متاحة على الجهاز');
      if (!mounted) return;
      setState(() => listening = true);
      await speech.listen(
        localeId: language == 'ar' ? 'ar' : 'en_US',
        onResult: (event) {
          if (mounted) setState(() => recognized = event.recognizedWords);
        },
        listenFor: const Duration(seconds: 45),
        pauseFor: const Duration(seconds: 4),
      );
    } catch (e) {
      if (mounted) setState(() => message = '$e');
    } finally { if (mounted) setState(() => busy = false); }
  }

  Future<void> translateCaptured() async {
    final phrase = recognized;
    if (phrase.trim().isEmpty || busy) return;
    final from = source;
    final to = target;
    setState(() { busy = true; message = ''; translated = ''; });
    try {
      await speech.stop();
      if (!mounted) return;
      setState(() => listening = false);
      final output = await widget.translate(phrase, from, to);
      if (!mounted) return;
      setState(() => translated = output);
      await _speakTranslation(output, to);
    } catch (_) {
      if (mounted) setState(() => message = 'تعذّرت الترجمة الصوتية. تحقق من الاتصال وحاول مرة أخرى.');
    } finally { if (mounted) setState(() => busy = false); }
  }

  Future<void> _speakTranslation(String output, String language) async {
    final languageName = language == 'ar' ? 'العربية' : 'الإنجليزية';
    try {
      final playback = await speakWithLocalVoice(
        text: output,
        language: language,
        availableVoices: () async => tts.getVoices,
        selectVoice: (voice) async => await tts.setVoice(voice) == 1,
        prepare: (rate) async {
          await tts.setSpeechRate(rate);
          if (mounted) await tts.awaitSpeakCompletion(true);
        },
        speak: (text) async => await tts.speak(text, focus: true) == 1,
        isActive: () => mounted,
      );
      if (mounted && playback == LocalVoiceResult.unavailable) {
        setState(() => message = 'لا يتوفر صوت محلي للنطق باللغة $languageName. نزّل صوتًا من إعدادات تحويل النص إلى كلام في الجهاز. الترجمة النصية متاحة.');
      }
    } catch (_) {
      if (mounted) setState(() => message = 'تعذّر تشغيل الصوت المحلي. تحقق من إعدادات النطق في الجهاز. الترجمة النصية متاحة.');
    }
  }

  @override void dispose() {
    speech.stop();
    tts.stop();
    super.dispose();
  }

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('محادثة صوتية بين شخصين')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('قد يحتاج التعرف على الصوت إلى الإنترنت حسب خدمات الجهاز. عند الضغط على «ترجمة ونطق»، يُرسل النص المتعرّف عليه إلى خدمة MyMemory للترجمة.'),
      const SizedBox(height: 20),
      Row(children: [
        Expanded(child: FilledButton.icon(
          onPressed: busy ? null : () => capture('ar'),
          icon: const Icon(Icons.mic), label: const Text('المتحدث بالعربية'))),
        const SizedBox(width: 8),
        Expanded(child: FilledButton.icon(
          onPressed: busy ? null : () => capture('en'),
          icon: const Icon(Icons.mic), label: const Text('English speaker'))),
      ]),
      if (listening) const Text('الميكروفون يعمل — اضغط الزر نفسه لإيقافه'),
      const SizedBox(height: 16),
      Text('الكلام المسموع:', style: Theme.of(context).textTheme.titleMedium),
      SelectableText(recognized.isEmpty ? '—' : recognized),
      const SizedBox(height: 12),
      FilledButton(onPressed: busy || recognized.trim().isEmpty ? null : translateCaptured,
        child: const Text('ترجمة ونطق')),
      const SizedBox(height: 16),
      Text('الترجمة:', style: Theme.of(context).textTheme.titleMedium),
      SelectableText(translated.isEmpty ? '—' : translated),
      if (message.isNotEmpty) Semantics(liveRegion: true, child: Text(message)),
    ]),
  );
}
