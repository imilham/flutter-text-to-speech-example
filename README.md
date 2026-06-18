# SpeechToText Form Demo

A modular Flutter application demonstrating a "Press-to-Talk" form with three fields using the `speech_to_text` plugin. Works on iOS and Android with optimized permission handling.

## 🚀 Features
- **Hold-to-Talk UI**: Gesture-based recording (Long press microphone icon).
- **Multi-field Support**: Independent text updates for 3 separate fields.
- **Visual Feedback**: Real-time status indicators ("Listening...", "Recording field X...").
- **Clean Architecture**: Separated into Controllers, Views, Widgets, and Services.

## 🛠 Project Structure
```
lib/
├── main.dart                  # Entry point
├── utils/                     # OS Permission handling & utilities
└── speech/
    ├── controllers/           # Business logic & STT state
    ├── views/                 # UI Screens
    └── widgets/               # Reusable UI components
```

## 📋 Setup & Permissions

### Android
1. **Permissions**: Added to `android/app/src/main/AndroidManifest.xml`:
   - `RECORD_AUDIO`
   - `INTERNET`
   - `RECOGNIZE_SPEECH` (under `<queries>` for Android 11+)
2. **Min SDK**: Requires `minSdkVersion 21` or higher.
3. **Google Services**: Ensure the device has "Google" app installed and enabled, as it provides the Speech Engine.

### iOS
1. **Usage Descriptions**: Added to `ios/Runner/Info.plist`:
   - `NSSpeechRecognitionUsageDescription`
   - `NSMicrophoneUsageDescription`
2. **Device**: Real devices are highly recommended over simulators for testing speech functionality.

## 🏃 Getting Started

1. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

2. **Run the App**:
   ```bash
   flutter run
   ```

3. **Usage Guide**:
   - **Step 1**: Open the app and wait for the "Status: initialized" message.
   - **Step 2**: **Long Press (Hold)** the blue microphone icon in any field.
   - **Step 3**: Speak clearly while holding. The icon will turn red, and a recording card will appear.
   - **Step 4**: Release the icon to stop listening. The text will automatically populate the field.

## ⚠️ Troubleshooting
- **No Text Appearance**: Confirm your internet connection. Some devices require a connection to process voice data via Google/Apple servers.
- **Permission Denied**: If you accidentally denied permissions, go to **Settings > Apps > Speeshtotext > Permissions** and manually allow Microphone access.
- **Simulator Issues**: Speech recognition often fails on desktop simulators; please use a physical hardware device for verification.

