import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class SpeechRecognitionService {
  SpeechRecognitionService({stt.SpeechToText? speech}) : _speech = speech ?? stt.SpeechToText();

  final stt.SpeechToText _speech;

  bool get isListening => _speech.isListening;
  bool get isAvailable => _speech.isAvailable;

  Future<bool> initialize({
    String localeId = 'en_US',
    void Function(String status)? onStatus,
    stt.SpeechErrorListener? onError,
  }) async {
    return await _speech.initialize(
      onStatus: onStatus,
      onError: onError,
    );
  }

  Future<bool> requestPermission() async {
    return _speech.initialize();
  }

  Future<bool> startListening({
    String localeId = 'en_US',
    required void Function(String text, bool isFinal) onResult,
  }) async {
    debugPrint('SpeechRecognitionService: START LISTENING');

    if (!await _speech.initialize()) {
      return false;
    }

    final available = await _speech.hasPermission;
    if (!available) {
      return false;
    }

    if (_speech.isListening) {
      await _speech.stop();
    }

    final options = stt.SpeechListenOptions(
      listenFor: const Duration(seconds: 6),
      pauseFor: const Duration(seconds: 3),
      localeId: localeId,
      cancelOnError: true,
      partialResults: true,
    );

    await _speech.listen(
      onResult: (result) {
        if (result.finalResult || result.recognizedWords.isNotEmpty) {
          onResult(result.recognizedWords, result.finalResult);
        }
        if (result.finalResult) {
          Future<void>.microtask(_speech.stop);
        }
      },
      listenOptions: options,
    );

    return _speech.isListening;
  }

  Future<void> stopListening() async {
    debugPrint('SpeechRecognitionService: STOP LISTENING');
    try {
      await _speech.stop();
    } catch (e) {
      debugPrint('SpeechRecognitionService: STOP LISTENING ERROR: $e');
    }
  }

  void dispose() {
    _speech.stop();
  }
}
