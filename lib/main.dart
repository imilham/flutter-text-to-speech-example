import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Speech to Text Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const SpeechFormScreen(),
    );
  }
}

class SpeechFormScreen extends StatefulWidget {
  const SpeechFormScreen({super.key});

  @override
  State<SpeechFormScreen> createState() => _SpeechFormScreenState();
}

class _SpeechFormScreenState extends State<SpeechFormScreen> {
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  
  // 3 Controllers for the fields
  final TextEditingController _desc1Controller = TextEditingController();
  final TextEditingController _desc2Controller = TextEditingController();
  final TextEditingController _desc3Controller = TextEditingController();

  // Track which field is currently listening
  int? _currentlyListeningIndex;

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  /// This has to happen only once per app
  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize(
      onError: (errorNotification) => print('Error: $errorNotification'),
      onStatus: (status) => print('Status: $status'),
    );
    setState(() {});
  }

  /// Each time to start a speech recognition session
  void _startListening(int index, TextEditingController controller) async {
    if (!_speechEnabled) {
      print('Speech not enabled');
      return;
    }

    // If already listening to another field, stop it first
    if (_speechToText.isListening) {
      await _speechToText.stop();
    }

    setState(() {
      _currentlyListeningIndex = index;
    });

    await _speechToText.listen(
      onResult: (result) {
        setState(() {
          controller.text = result.recognizedWords;
        });
      },
    );
  }

  /// Manually stop the active speech recognition session
  void _stopListening() async {
    await _speechToText.stop();
    setState(() {
      _currentlyListeningIndex = null;
    });
  }

  @override
  void dispose() {
    _desc1Controller.dispose();
    _desc2Controller.dispose();
    _desc3Controller.dispose();
    super.dispose();
  }

  Widget _buildSpeechField({
    required int index,
    required String label,
    required TextEditingController controller,
  }) {
    bool isListening = _currentlyListeningIndex == index && _speechToText.isListening;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        maxLines: null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: IconButton(
            icon: Icon(
              isListening ? Icons.mic : Icons.mic_none,
              color: isListening ? Colors.red : null,
            ),
            onPressed: () {
              if (isListening) {
                _stopListening();
              } else {
                _startListening(index, controller);
              }
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Description Form'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Tap the microphone to start speaking for each field',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildSpeechField(
              index: 1,
              label: 'Description 1',
              controller: _desc1Controller,
            ),
            _buildSpeechField(
              index: 2,
              label: 'Description 2',
              controller: _desc2Controller,
            ),
            _buildSpeechField(
              index: 3,
              label: 'Description 3',
              controller: _desc3Controller,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Handle form submission
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Form Submitted')),
                );
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}

