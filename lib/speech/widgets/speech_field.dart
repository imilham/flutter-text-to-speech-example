import 'package:flutter/material.dart';

class SpeechField extends StatelessWidget {
  final int index;
  final String label;
  final TextEditingController controller;
  final bool isActive;
  final bool isListening;
  final VoidCallback onLongPressStart;
  final VoidCallback onLongPressEnd;

  const SpeechField({
    super.key,
    required this.index,
    required this.label,
    required this.controller,
    required this.isActive,
    required this.isListening,
    required this.onLongPressStart,
    required this.onLongPressEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        maxLines: null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: GestureDetector(
            onLongPressStart: (_) => onLongPressStart(),
            onLongPressEnd: (_) => onLongPressEnd(),
            child: Icon(
              isActive ? Icons.mic : Icons.mic_none,
              color: isActive ? Colors.red : Colors.blue,
              size: 30,
            ),
          ),
          helperText: isActive ? 'Listening...' : 'Hold mic to speak',
        ),
      ),
    );
  }
}
