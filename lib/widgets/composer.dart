import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../theme/colors.dart';
import '../utils/brutal_box.dart';
import '../utils/constants.dart';
import 'message_input.dart';
import 'mic_button.dart';
import 'send_button.dart';

/// Sticky bottom bar: mic (voice input), expandable input, send button.
class ChatComposer extends StatefulWidget {
  const ChatComposer({super.key, required this.onSend});

  final ValueChanged<String> onSend;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final TextEditingController _controller = TextEditingController();
  final SpeechToText _speech = SpeechToText();
  bool _hasText = false;
  bool _isListening = false;
  bool _initialized = false;

  @override
  void dispose() {
    _controller.dispose();
    _speech.stop();
    super.dispose();
  }

  void _handleChanged(String value) {
    setState(() => _hasText = value.trim().isNotEmpty);
  }

  void _handleSend() {
    final String text = _controller.text.trim();
    if (text.isEmpty || _isListening) return;
    widget.onSend(text);
    _controller.clear();
    setState(() => _hasText = false);
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speech.stop();
      return;
    }

    if (!_initialized) {
      _initialized = await _speech.initialize(
        onStatus: (String status) {
          if (status == 'notListening' || status == 'done') {
            if (mounted && _isListening) {
              setState(() => _isListening = false);
            }
          }
        },
        onError: (SpeechRecognitionError error) {
          if (mounted && _isListening) {
            setState(() => _isListening = false);
          }
        },
      );
      if (!_initialized) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Speech recognition is not available')),
          );
        }
        return;
      }
    }

    setState(() => _isListening = true);
    await _speech.listen(
      onResult: (SpeechRecognitionResult result) {
        final String text = result.recognizedWords;
        _controller.text = text;
        _controller.selection = TextSelection.collapsed(offset: text.length);
        _handleChanged(text);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: brutalDecoration(color: AppColors.white),
      padding: const EdgeInsets.all(AppConstants.spacingSm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          MicButton(active: _isListening, onPressed: _toggleListening),
          const SizedBox(width: AppConstants.spacingSm),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingSm,
                vertical: AppConstants.spacingXs,
              ),
              child: MessageInput(
                controller: _controller,
                onChanged: _handleChanged,
                listening: _isListening,
              ),
            ),
          ),
          const SizedBox(width: AppConstants.spacingSm),
          SendButton(
            enabled: _hasText && !_isListening,
            onPressed: _handleSend,
          ),
        ],
      ),
    );
  }
}
