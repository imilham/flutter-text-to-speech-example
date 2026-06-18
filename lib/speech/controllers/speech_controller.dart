import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../utils/permission_utils.dart';

class SpeechController extends ChangeNotifier {
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _lastStatus = '';
  String _lastError = '';
  int? _activeFieldIndex;
  String _currentLocaleId = '';

  bool get isSpeechEnabled => _speechEnabled;
  String get lastStatus => _lastStatus;
  String get lastError => _lastError;
  int? get activeFieldIndex => _activeFieldIndex;
  bool get isListening => _speechToText.isListening;

  Future<void> initSpeech() async {
    debugPrint('SpeechController: Initializing...');
    
    try {
      _speechEnabled = await _speechToText.initialize(
        debugLogging: true,
        onStatus: (status) {
          debugPrint('Speech Status Callback: $status');
          _lastStatus = status;
          notifyListeners();
        },
        onError: (errorNotification) {
          debugPrint('Speech Error Callback: ${errorNotification.errorMsg}');
          _lastError = errorNotification.errorMsg;
          notifyListeners();
        },
      );
      
      if (!_speechEnabled) {
         debugPrint('SpeechController: Engine init returned false. Checking manual permissions...');
         _speechEnabled = await PermissionUtils.requestSpeechPermissions(_speechToText);
      }
      
      if (_speechEnabled) {
        var systemLocale = await _speechToText.systemLocale();
        _currentLocaleId = systemLocale?.localeId ?? 'en_US';
      }
      
      debugPrint('SpeechController: speechEnabled = $_speechEnabled, locale = $_currentLocaleId');
    } catch (e) {
      debugPrint('SpeechController: Initialization Exception: $e');
      _lastError = e.toString();
      _speechEnabled = false;
    }
    notifyListeners();
  }

  void startListening({
    required int index,
    required Function(String) onTextResult,
  }) async {
    _lastError = '';
    
    if (!_speechEnabled) {
      await initSpeech();
    }

    if (_speechEnabled) {
      _activeFieldIndex = index;
      notifyListeners();

      debugPrint('SpeechController: Starting to listen for field $index...');
      
      // We use a small delay on Android because sometimes the mic takes a second 
      // to warm up after the session starts, causing the first word to be missed.
      await _speechToText.listen(
        onResult: (SpeechRecognitionResult result) {
          debugPrint('SpeechController: Result received: ${result.recognizedWords}');
          onTextResult(result.recognizedWords);
        },
        onSoundLevelChange: (level) {
          // Monitor if level changes from -2.0. If it doesn't, mic is hardware locked.
          if (level > 0) debugPrint('[Sound Level]: $level');
        },
        listenOptions: SpeechListenOptions(
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 5),
          partialResults: true,
          cancelOnError: false,
          listenMode: ListenMode.dictation,
          localeId: _currentLocaleId,
        ),
      );
    } else {
       _lastError = 'Microphone not available. Check Android Permissions.';
       notifyListeners();
    }
  }

  void stopListening() async {
    debugPrint('SpeechController: Stopping listening...');
    await _speechToText.stop();
    _activeFieldIndex = null;
    notifyListeners();
  }
}
