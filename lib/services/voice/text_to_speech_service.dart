import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TextToSpeechService {
  TextToSpeechService({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _configured = false;
  Completer<void>? _completion;

  void _completeSpeech() {
    if (!(_completion?.isCompleted ?? true)) {
      _completion!.complete();
    }
  }

  Future<void> initialize({void Function()? onStart, void Function()? onComplete}) async {
    _tts.setStartHandler(onStart ?? () {});
    _tts.setCompletionHandler(() {
      _completeSpeech();
      onComplete?.call();
    });
    _tts.setCancelHandler(() {
      _completeSpeech();
      onComplete?.call();
    });
    _tts.setErrorHandler((_) {
      _completeSpeech();
      onComplete?.call();
    });

    try {
      await _tts.setLanguage('en-US');
      await _tts.setEngine('com.google.android.tts');
    } catch (error) {
      debugPrint('TextToSpeechService: preferred engine unavailable: $error');
    }

    try {
      final voices = await _tts.getVoices;
      final voice = _selectGoogleFemaleEnglishVoice(voices);
      if (voice != null) {
        await _tts.setVoice(voice);
        debugPrint('TextToSpeechService: selected voice ${voice['name']}');
      }
    } catch (error) {
      debugPrint('TextToSpeechService: voice discovery unavailable: $error');
    }

    _configured = true;
  }

  Map<String, String>? _selectGoogleFemaleEnglishVoice(dynamic voices) {
    if (voices is! List) {
      return null;
    }

    final candidates = voices.whereType<Map>().map((voice) {
      return voice.map((key, value) => MapEntry(key.toString(), value.toString()));
    }).where((voice) {
      final language = (voice['locale'] ?? voice['language'] ?? '').toLowerCase().replaceAll('_', '-');
      return language == 'en-us' || language.startsWith('en-us-');
    }).toList();

    if (candidates.isEmpty) {
      return null;
    }

    final googleFemale = candidates.where((voice) {
      final name = (voice['name'] ?? '').toLowerCase();
      return name.contains('google') && (name.contains('female') || name.contains('woman') || name.contains('en-us-x-sfg'));
    }).toList();
    if (googleFemale.isNotEmpty) {
      return googleFemale.first;
    }

    final namedFemale = candidates.where((voice) {
      final name = (voice['name'] ?? '').toLowerCase();
      return name.contains('female') || name.contains('woman') || name.contains('sfg');
    }).toList();
    return (namedFemale.isNotEmpty ? namedFemale : candidates).first;
  }

  Future<void> speak(String text) async {
    if (!_configured) {
      await initialize();
    }
    _completion = Completer<void>();
    await _tts.speak(text);
    try {
      await _completion!.future.timeout(const Duration(seconds: 45));
    } on TimeoutException {
      debugPrint('TextToSpeechService: speech completion timed out');
    } finally {
      _completion = null;
    }
  }

  Future<void> stop() async {
    _completeSpeech();
    await _tts.stop();
  }

  void dispose() {
    _completeSpeech();
    _tts.stop();
  }
}
