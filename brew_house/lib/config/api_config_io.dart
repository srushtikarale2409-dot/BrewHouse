import 'dart:io' show Platform;

/// API URL used on Android, iOS, Windows, macOS, and Linux.
///
/// For a real Android device connected via USB, run this once per session
/// (phone plugged in, before `flutter run`):
///   adb reverse tcp:8000 tcp:8000
/// This forwards the device's localhost:8000 to your computer's
/// localhost:8000 over the USB debug connection — so 127.0.0.1 on the
/// phone actually reaches your backend on the PC.
///
/// If you switch to the Android EMULATOR instead of a real device, change
/// the Android branch back to 'http://10.0.2.2:8000' — the emulator uses
/// its own virtual network and 127.0.0.1/adb reverse won't apply the same way.
String get apiBaseUrl {
  if (Platform.isAndroid) {
    return 'http://127.0.0.1:8000';
  }

  // iOS simulator and desktop platforms.
  return 'http://127.0.0.1:8000';
}

/* 
Is the app running on Android?
        │
    ┌───┴───┐
   YES      NO
    │        │
    ▼        ▼
10.0.2.2   127.0.0.1
    │        │
    └───┬────┘
        ▼
      :8000
        │
        ▼
   FastAPI backend
*/