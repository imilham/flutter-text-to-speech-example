import 'package:flutter/material.dart';
import '../controllers/speech_controller.dart';
import '../widgets/speech_field.dart';

class SpeechFormScreen extends StatefulWidget {
  const SpeechFormScreen({super.key});

  @override
  State<SpeechFormScreen> createState() => _SpeechFormScreenState();
}

class _SpeechFormScreenState extends State<SpeechFormScreen> {
  late final SpeechController _speechController;
  
  final TextEditingController _controller1 = TextEditingController();
  final TextEditingController _controller2 = TextEditingController();
  final TextEditingController _controller3 = TextEditingController();

  @override
  void initState() {
    super.initState();
    _speechController = SpeechController();
    _speechController.initSpeech();
  }

  void _startListening(int index, TextEditingController controller) {
    _speechController.startListening(
      index: index,
      onTextResult: (text) {
        if (mounted) {
          setState(() {
            controller.text = text;
            controller.selection = TextSelection.fromPosition(
              TextPosition(offset: controller.text.length),
            );
          });
        }
      },
    );
  }

  void _stopListening() {
    _speechController.stopListening();
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    _controller3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Form'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: ListenableBuilder(
          listenable: _speechController,
          builder: (context, child) {
            return Column(
              children: [
                SpeechField(
                  index: 1,
                  label: 'Description 1',
                  controller: _controller1,
                  isActive: _speechController.activeFieldIndex == 1,
                  isListening: _speechController.isListening,
                  onLongPressStart: () => _startListening(1, _controller1),
                  onLongPressEnd: _stopListening,
                ),
                SpeechField(
                  index: 2,
                  label: 'Description 2',
                  controller: _controller2,
                  isActive: _speechController.activeFieldIndex == 2,
                  isListening: _speechController.isListening,
                  onLongPressStart: () => _startListening(2, _controller2),
                  onLongPressEnd: _stopListening,
                ),
                SpeechField(
                  index: 3,
                  label: 'Description 3',
                  controller: _controller3,
                  isActive: _speechController.activeFieldIndex == 3,
                  isListening: _speechController.isListening,
                  onLongPressStart: () => _startListening(3, _controller3),
                  onLongPressEnd: _stopListening,
                ),
                
                const SizedBox(height: 20),
                
                // Status Indicator
                if (_speechController.activeFieldIndex != null && _speechController.isListening)
                  Card(
                    color: Colors.red.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          const Icon(Icons.record_voice_over, color: Colors.red),
                          const SizedBox(width: 10),
                          Text(
                            'Recording field ${_speechController.activeFieldIndex}...',
                            style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),

                if (_speechController.lastError.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      'Error: ${_speechController.lastError}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                
                if (_speechController.lastStatus.isNotEmpty)
                  Text(
                    'Status: ${_speechController.lastStatus}',
                    style: const TextStyle(color: Colors.grey),
                  ),

                const SizedBox(height: 30),
                
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Form Submitted Successfully')),
                    );
                  },
                  child: const Text('SUBMIT'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
