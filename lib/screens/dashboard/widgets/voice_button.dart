import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../voice/voice_assistant_screen.dart';

class VoiceButton extends StatelessWidget {
  const VoiceButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          barrierColor: Colors.black54,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
          ),
          builder: (_) => const VoiceAgentBottomSheet(),
        );
      },
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 8,
      child: const Icon(Icons.mic_rounded, size: 28),
    );
  }
}
