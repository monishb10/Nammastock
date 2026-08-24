import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_error.dart';

import '../../services/ai/gemini_service.dart';
import '../../services/ai/assistant_memory_service.dart';
import '../../services/ai/shopping_list_agent_service.dart';
import '../../services/voice/speech_recognition_service.dart';
import '../../services/voice/text_to_speech_service.dart';
import '../../providers/regular_list_provider.dart';

class VoiceAgentBottomSheet extends ConsumerStatefulWidget {
  const VoiceAgentBottomSheet({super.key});

  @override
  ConsumerState<VoiceAgentBottomSheet> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends ConsumerState<VoiceAgentBottomSheet> {
  final SpeechRecognitionService _speechService = SpeechRecognitionService();
  final GeminiService _geminiService = GeminiService();
  final ShoppingListAgentService _shoppingListAgentService = ShoppingListAgentService();
  final AssistantMemoryService _assistantMemoryService = AssistantMemoryService();
  final TextToSpeechService _textToSpeech = TextToSpeechService();
  Timer? _listenTimer;
  bool _isListening = false;
  bool _isStartingListening = false;
  bool _isClosing = false;
  bool _isGeneratingResponse = false;
  bool _hasProcessedCurrentUtterance = false;
  String _status = 'How can I help you?';
  String _recognizedText = '';
  String _assistantResponse = '';
  String _errorMessage = '';
  String _conversationContext = '';

  bool get _hasConversation => _recognizedText.isNotEmpty || _assistantResponse.isNotEmpty || _errorMessage.isNotEmpty;

  String get _panelLabel {
    if (_status == 'Speech recognition unavailable' || _status == 'Microphone permission denied' || _status == 'Speech recognition error') {
      return _status;
    }
    if (_isListening) {
      return 'Listening...';
    }
    if (_isGeneratingResponse) {
      return 'Thinking...';
    }
    if (_status == 'Speaking...') {
      return 'Speaking...';
    }
    if (_hasConversation) {
      return 'Ready when you are';
    }
    return 'Try saying';
  }

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _startListening();
      }
    });
    _textToSpeech.initialize(
      onStart: () {
        if (mounted) {
          setState(() => _status = 'Speaking...');
        }
      },
      onComplete: () {
        if (mounted) {
          setState(() => _status = 'Ready for the next command.');
        }
      },
    );
  }

  Future<void> _initializeSpeech() async {
    final available = await _speechService.initialize(
      onStatus: _handleSpeechStatus,
      onError: (SpeechRecognitionError error) {
        _handleSpeechError(error.errorMsg);
      },
    );
    if (!available && mounted) {
      setState(() {
        _status = 'Speech recognition unavailable';
        _errorMessage = 'Speech recognition is not available on this device.';
      });
    }
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      debugPrint('VoiceAssistant: MANUAL STOP REQUEST');
      await _stopListening();
      return;
    }

    await _startListening();
  }

  Future<void> _startListening() async {
    if (_isListening || _isStartingListening || _isGeneratingResponse || _isClosing) {
      return;
    }

    _isStartingListening = true;
    try {
      await _startListeningSession();
    } finally {
      _isStartingListening = false;
    }
  }

  Future<void> _startListeningSession() async {

    final permission = await Permission.microphone.request();
    if (permission != PermissionStatus.granted) {
      if (mounted) {
        setState(() {
          _status = 'Microphone permission denied';
          _errorMessage = 'Please allow microphone access to use voice recognition.';
        });
      }
      return;
    }

    _cancelListenTimer();

    final started = await _speechService.startListening(
      localeId: 'en_US',
      onResult: (text, isFinal) {
        if (!mounted) {
          return;
        }
        setState(() {
          _recognizedText = text.trim();
          _status = 'Listening...';
        });
        if (isFinal && text.trim().isNotEmpty) {
          debugPrint('VoiceAssistant: final speech result received; processing immediately');
          unawaited(_stopListening());
        }
      },
    );

    if (!mounted) {
      return;
    }

    if (!started) {
      _cancelListenTimer();
      setState(() {
        _status = 'Speech recognition unavailable';
        _errorMessage = 'Could not start speech recognition.';
      });
      return;
    }

    _startListenTimer();

    setState(() {
      _isListening = true;
      _status = 'Listening...';
      _errorMessage = '';
      _assistantResponse = '';
      _recognizedText = '';
      _hasProcessedCurrentUtterance = false;
    });
  }

  Future<void> _stopListening() async {
    if (_hasProcessedCurrentUtterance || (!_isListening && _listenTimer == null)) {
      return;
    }

    _hasProcessedCurrentUtterance = true;

    debugPrint('VoiceAssistant: STOP LISTENING');
    _cancelListenTimer();
    _isListening = false;

    await _speechService.stopListening();

    if (!mounted) {
      return;
    }

    setState(() {
      _status = 'Processing your request...';
    });

    if (_recognizedText.isNotEmpty) {
      await _processRecognizedText();
    } else if (mounted) {
      setState(() {
        _status = 'Ready for the next command.';
      });
    }
  }

  void _handleSpeechStatus(String status) {
    debugPrint('VoiceAssistant: STATUS: $status');
    if (status == 'done' || status == 'notListening') {
      if (_isListening) {
        _stopListening();
      }
    }
  }

  void _handleSpeechError(String error) {
    debugPrint('VoiceAssistant: ERROR: $error');
    _cancelListenTimer();
    _isListening = false;
    _speechService.stopListening();
    if (mounted) {
      setState(() {
        _status = 'Speech recognition error';
        _errorMessage = error;
      });
    }
  }

  void _startListenTimer() {
    _cancelListenTimer();
    _listenTimer = Timer(const Duration(seconds: 6), () async {
      debugPrint('VoiceAssistant: TIMER FIRED');
      if (!mounted || !_isListening) {
        return;
      }
      await _stopListening();
    });
  }

  void _cancelListenTimer() {
    _listenTimer?.cancel();
    _listenTimer = null;
  }

  Future<void> _fetchAssistantResponse() async {
    if (!mounted) {
      return;
    }

    setState(() {
      _isGeneratingResponse = true;
      _errorMessage = '';
      _assistantResponse = '';
    });

    final memoryContext = await _assistantMemoryService.getContext();
    final assistantText = await _geminiService.fetchAssistantResponse(
      _recognizedText,
      memoryContext: memoryContext,
      conversationContext: _conversationContext,
    );

    if (!mounted) {
      return;
    }

    final commandResult = await _shoppingListAgentService.parseAndExecute(
      assistantText,
      ref,
      userPrompt: _recognizedText,
    );

    final isStructuredResponse = assistantText.trimLeft().startsWith('{') || assistantText.trimLeft().startsWith('[') || assistantText.trimLeft().startsWith('```');
    final responseText = isStructuredResponse ? commandResult.message : assistantText;

    setState(() {
      _isGeneratingResponse = false;
      _status = 'Ready for the next command.';
      _assistantResponse = responseText;
      _conversationContext = 'User: $_recognizedText\nAssistant: $responseText';
    });

    if (!isStructuredResponse || commandResult.executed || commandResult.needsMoreInfo) {
      await _textToSpeech.speak(responseText);
    }
      if (mounted && commandResult.needsMoreInfo) {
        await _toggleListening();
      }
  }

  List<String>? _parseLocalAddCommand(String text) {
    var command = text.trim().replaceFirst(RegExp(r'[.!?]+$'), '');
    command = command.replaceFirst(RegExp(r'^(?:please\s+|can\s+you\s+|could\s+you\s+)?add\s+', caseSensitive: false), '');
    command = command.replaceFirst(RegExp(r'\s+please$', caseSensitive: false), '').trim();
    if (command.isEmpty || command.contains(RegExp(r'\b(?:to|in|on)\b', caseSensitive: false))) {
      return null;
    }

    final items = command.split(RegExp(r'\s+and\s+|\s*,\s*', caseSensitive: false)).map((item) => item.trim()).where((item) => item.isNotEmpty).toList();
    if (items.isEmpty || items.any((item) => item.length > 80)) {
      return null;
    }
    return items;
  }

  Future<void> _processRecognizedText() async {
    final localItems = _parseLocalAddCommand(_recognizedText);
    if (localItems != null) {
      debugPrint('VoiceAssistant: local fast path recognized items=${localItems.join(', ')}');
      final itemNames = localItems.map((item) => item[0].toUpperCase() + item.substring(1)).toList();
      final response = '${itemNames.join(' and ')} added to Regular List.';
      setState(() {
        _status = 'Ready for the next command.';
        _assistantResponse = response;
        _isGeneratingResponse = false;
      });
      for (final item in localItems) {
        debugPrint('VoiceAssistant: adding directly to Regular List item="$item"');
        unawaited(
          ref.read(regularListProvider.notifier).addItem(item).then((_) {
            debugPrint('VoiceAssistant: local add completed item="$item"');
          }).catchError((error) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save $item: $error')));
            }
          }),
        );
      }
      unawaited(_textToSpeech.speak(response));
      return;
    }

    debugPrint('VoiceAssistant: local parser could not safely parse command; using Gemini fallback');
    await _fetchAssistantResponse();
  }

  Future<void> _closeSheet() async {
    _isClosing = true;
    _cancelListenTimer();
    if (_isListening) {
      _isListening = false;
      await _speechService.stopListening();
    }
    await _textToSpeech.stop();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _isClosing = true;
    _cancelListenTimer();
    _textToSpeech.dispose();
    _speechService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return _buildAssistantPanel(constraints.maxHeight);
        },
      ),
    );
  }

  Widget _buildAssistantPanel(double availableHeight) {
    final panelMaxHeight = availableHeight * 0.52;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 560, maxHeight: panelMaxHeight.clamp(220, 420)),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
            decoration: BoxDecoration(
              color: const Color(0xFF242321),
              borderRadius: BorderRadius.circular(32),
              boxShadow: const [
                BoxShadow(color: Color(0x26000000), blurRadius: 28, offset: Offset(0, 10)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF68645C),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text('✦', style: GoogleFonts.poppins(color: const Color(0xFFE5B56A), fontSize: 20, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _panelLabel,
                        style: GoogleFonts.poppins(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (_isGeneratingResponse) _buildThinkingDots(),
                    IconButton(
                      tooltip: 'Close assistant',
                      onPressed: _closeSheet,
                      icon: const Icon(Icons.close_rounded, color: Color(0xFFBDB8AF), size: 20),
                    ),
                  ],
                ),
                if (_hasConversation) ...[
                  const SizedBox(height: 16),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_recognizedText.isNotEmpty) _buildConversationLine('You', _recognizedText),
                          if (_assistantResponse.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            _buildConversationLine('Gemini', _assistantResponse),
                          ],
                          if (_errorMessage.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(_errorMessage, style: GoogleFonts.poppins(color: const Color(0xFFFFB4AB), fontSize: 13, height: 1.35)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Center(child: _buildMicrophoneButton()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConversationLine(String label, String text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.poppins(color: const Color(0xFFBDB8AF), fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 3),
        Text(text, style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, height: 1.4)),
      ],
    );
  }

  Widget _buildMicrophoneButton() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      width: _isListening ? 68 : 58,
      height: _isListening ? 68 : 58,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _isListening ? const Color(0xFFE5B56A) : const Color(0xFF3C3A36),
        boxShadow: _isListening
            ? const [BoxShadow(color: Color(0x66E5B56A), blurRadius: 20, spreadRadius: 5)]
            : null,
      ),
      child: IconButton(
        tooltip: _isListening ? 'Stop listening' : 'Start listening',
        onPressed: _toggleListening,
        icon: Icon(_isListening ? Icons.stop_rounded : Icons.mic_none_rounded, color: _isListening ? const Color(0xFF242321) : Colors.white, size: 25),
      ),
    );
  }

  Widget _buildThinkingDots() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        3,
        (index) => Padding(
          padding: const EdgeInsets.only(left: 3),
          child: AnimatedContainer(
            duration: Duration(milliseconds: 300 + index * 120),
            width: 5,
            height: 5,
            decoration: const BoxDecoration(color: Color(0xFFE5B56A), shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}
