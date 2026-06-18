import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class SpeechController extends ChangeNotifier {
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _lastStatus = '';
  String _lastError = '';
  int? _activeFieldIndex;

  bool get isSpeechEnabled => _speechEnabled;
  String get lastStatus => _lastStatus;
  String get lastError => _lastError;
  int? get activeFieldIndex => _activeFieldIndex;
  bool get isListening => _speechToText.isListening;

  Future<void> initSpeech() async {
    try {
      _speechEnabled = await _speechToText.initialize(
        debugLogging: true,
        onStatus: (status) {
          _lastStatus = status;
          notifyListeners();
        },
        onError: (errorNotification) {
          _lastError = errorNotification.errorMsg;
          notifyListeners();
        },
      );
    } catch (e) {
      _lastError = e.toString();
      _speechEnabled = false;
    }
    notifyListeners();
  }

  void startListening({
    required int index,
    required Function(String) onTextResult,
  }) async {
    if (!_speechEnabled) {
      await initSpeech();
    }

    if (_speechEnabled) {
      _activeFieldIndex = index;
      _lastError = '';
      notifyListeners();

      await _speechToText.listen(
        onResult: (SpeechRecognitionResult result) {
          onTextResult(result.recognizedWords);
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 5),
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
      );
    }
  }

  void stopListening() async {
    await _speechToText.stop();
    _activeFieldIndex = null;
    notifyListeners();
  }
}
