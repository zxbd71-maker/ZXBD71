# ZXBD22 SHIELD AI — Android starter v1.0

This is a **free personal-use prototype scaffold**, not a finished AI service or a built APK.

## Included
- Dark chat interface branded ZXBD22 SHIELD AI
- Text message UI
- Speech-to-text input (device/platform speech recognition; availability and language support vary)
- Text-to-speech playback (device/platform voice availability varies)
- Simple local demo replies

## Important limitation
The current reply engine is a small local demo, **not a real general-purpose AI model**. It does not connect to an AI provider, cloud backend, login, database, or camera. Real open-ended AI responses and true live conversational voice require a backend and may incur usage costs. Keep provider API keys on the backend; never embed secret keys in the Android app.

## Build an APK
1. Install Flutter SDK and Android Studio on a computer.
2. Create a fresh Flutter app: `flutter create zxbd22_shield_ai`
3. Copy this package's `lib/`, `pubspec.yaml`, and Android manifest into the generated project (merge the manifest if needed).
4. From the project folder run:
   - `flutter pub get`
   - `flutter run` (test on a connected Android phone)
   - `flutter build apk --release`
5. The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`.

## Privacy
Microphone permission is used only for speech input when the user taps the microphone. This prototype does not intentionally upload chat messages to a server. Platform speech recognition may rely on device services; review Android/device privacy settings.
