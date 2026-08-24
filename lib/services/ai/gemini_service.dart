import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

class GeminiService {
  GeminiService({FirebaseAI? firebaseAI}) : _firebaseAI = firebaseAI ?? FirebaseAI.googleAI();

  final FirebaseAI _firebaseAI;

  static const String _model = 'gemini-3.6-flash';
  GenerativeModel? _modelInstance;

  GenerativeModel _getModel() {
    return _modelInstance ??= _firebaseAI.generativeModel(
      model: _model,
      systemInstruction: Content.system(
        'You add requested shopping items to the Regular List only. Return JSON with action add_list_item and parameters list_type regular and item, or steps for multiple items. Do not ask for a destination or mention other app modules. Preserve quantity and unit when provided. Keep responses concise.',
      ),
    );
  }

  Future<String> fetchAssistantResponse(
    String userPrompt, {
      String memoryContext = '',
      String conversationContext = '',
    }) async {
    final prompt = userPrompt.trim();
    if (prompt.isEmpty) {
      debugPrint('Gemini: empty recognized text received.');
      return 'Please say something for the assistant to respond to.';
    }

    debugPrint('Gemini: recognized text="$prompt"');
    debugPrint('Gemini: reusing model with name=$_model');

    try {
      final model = _getModel();
      debugPrint('Gemini: model ready for $_model');

      final contextPrompt = [
        if (memoryContext.trim().isNotEmpty) 'Known user preferences: $memoryContext',
        if (conversationContext.trim().isNotEmpty) 'Recent conversation: $conversationContext',
        'User request: $prompt',
      ].join('\n');

      debugPrint('Gemini: AI request start for model=$_model; prompt length=${contextPrompt.length}');
      final response = await model.generateContent([Content.text(contextPrompt)]);
      final text = response.text?.trim();

      if (text == null || text.isEmpty) {
        debugPrint('Gemini: empty response received for prompt: $prompt');
        return 'I could not generate a response right now.';
      }

      debugPrint('Gemini: AI response received: $text');
      return text;
    } on FirebaseAIException catch (e, stackTrace) {
      debugPrint('Gemini: FirebaseAIException message=${e.message}');
      debugPrint('Gemini: exception=${e.toString()}');
      debugPrint('Gemini: stackTrace=$stackTrace');
      return 'The AI assistant is temporarily unavailable. Please try again.';
    } catch (e, stackTrace) {
      debugPrint('Gemini: unexpected exception=$e');
      debugPrint('Gemini: stackTrace=$stackTrace');
      return 'Unable to get a response from the AI assistant.';
    }
  }
}
