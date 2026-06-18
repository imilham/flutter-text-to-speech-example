import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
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
  String _lastStatus = '';
  String _lastError = '';
  
  final TextEditingController _controller1 = TextEditingController();
  final TextEditingController _controller2 = TextEditingController();
  final TextEditingController _controller3 = TextEditingController();

  int? _activeFieldIndex;

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  /// This has to happen only once per app
  Future<void> _initSpeech() async {
    try {
      _speechEnabled = await _speechToText.initialize(
        debugLogging: true,
        onStatus: (status) {
          debugPrint('Speech Status: $status');
          setState(() {
            _lastStatus = status;
          });
        },
        onError: (errorNotification) {
          debugPrint('Speech Error: ${errorNotification.errorMsg}');
          setState(() {
            _lastError = errorNotification.errorMsg;
          });
        },
      );
      debugPrint('Speech Enabled: $_speechEnabled');
    } catch (e) {
      debugPrint('Speech Init Exception: $e');
      _speechEnabled = false;
    }
    setState(() {});
  }

  /// Start listening and update the specific controller
  void _startListening(int index, TextEditingController controller) async {
    if (!_speechEnabled) {
      debugPrint('Speech not enabled, attempting to initialize...');
      await _initSpeech();
    }

    if (_speechEnabled) {
      setState(() {
        _activeFieldIndex = index;
        _lastError = '';
      });

      await _speechToText.listen(
        onResult: (SpeechRecognitionResult result) {
          setState(() {
            // Update the text field with recognized words
            controller.text = result.recognizedWords;
            // Keep cursor at the end
            controller.selection = TextSelection.fromPosition(
              TextPosition(offset: controller.text.length),
            );
          });
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 5),
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Speech recognition not available. Check permissions.')),
      );
    }
  }

  /// Stop the active listening session
  void _stopListening() async {
    await _speechToText.stop();
    setState(() {
      _activeFieldIndex = null;
    });
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    _controller3.dispose();
    super.dispose();
  }

  Widget _buildField(int index, String label, TextEditingController controller) {
    bool isActive = _activeFieldIndex == index;
    bool isListening = isActive && _speechToText.isListening;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        maxLines: null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: GestureDetector(
            onLongPressStart: (_) => _startListening(index, controller),
            onLongPressEnd: (_) => _stopListening(),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Form'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            _buildField(1, 'Description 1', _controller1),
            _buildField(2, 'Description 2', _controller2),
            _buildField(3, 'Description 3', _controller3),
            
            const SizedBox(height: 20),
            
            // Status Indicator
            if (_activeFieldIndex != null && _speechToText.isListening)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      const Icon(Icons.record_voice_over, color: Colors.red),
                      const SizedBox(width: 10),
                      Text(
                        'Recording field $_activeFieldIndex...',
                        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),

            if (_lastError.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text('Error: $_lastError', style: const TextStyle(color: Colors.red)),
              ),
            
            if (_lastStatus.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text('Status: $_lastStatus', style: const TextStyle(color: Colors.grey)),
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
        ),
      ),
    );
  }
}
