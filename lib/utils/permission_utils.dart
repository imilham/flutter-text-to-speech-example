import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

class PermissionUtils {
  static Future<bool> requestSpeechPermissions(SpeechToText speechEngine) async {
    if (Platform.isAndroid) {
      debugPrint('PermissionUtils: Checking Android Microphone Permission...');
      
      // 1. Check system microphone permission
      var status = await Permission.microphone.status;
      debugPrint('PermissionUtils: Current status: $status');
      
      if (!status.isGranted) {
        debugPrint('PermissionUtils: Requesting system microphone permission...');
        status = await Permission.microphone.request();
        debugPrint('PermissionUtils: New status after request: $status');
      }

      // 2. The speech_to_text plugin HAS to be initialized before calling hasPermission
      // but we call this during initialization. So we check if the SDK allows it.
      debugPrint('PermissionUtils: Checking SpeechEngine.hasPermission...');
      final engineHasPermission = await speechEngine.hasPermission;
      debugPrint('PermissionUtils: Engine hasPermission: $engineHasPermission');
      
      return status.isGranted; // On Android, system permission is the primary blocker
    }
    
    return await speechEngine.hasPermission;
  }
}
