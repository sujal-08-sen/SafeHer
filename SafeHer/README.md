# SafeHer

A women-safety SOS app for Android, built with Flutter. One tap on the big red
button starts a 5-second countdown. When the countdown ends the app captures a
GPS fix, starts continuous audio recording in 2-minute chunks, records video
from the rear camera, sends a detailed SMS with a live Google Maps link to every
saved contact, plays a loud siren and calls the first personal contact. A second
tap stops everything and saves the last recording files.

Theme: emergency red `#D81E3F` with the soft pink `#FDE7EC`.

- App name: **SafeHer**
- Package / applicationId: **com.safeher.app**
- State management: **Provider**
- Packages: `provider`, `permission_handler`, `geolocator`, `record`, `camera`,
  `shared_preferences`, `path_provider`, `audioplayers`, `url_launcher`

---

## 1. Project structure

```
SafeHer/
├── pubspec.yaml                      dependencies, assets, app version
├── analysis_options.yaml             flutter_lints rules
├── README.md
├── assets/
│   ├── audio/siren.wav               looping siren, played offline
│   └── images/logo.png               in-app logo
├── android/
│   ├── build.gradle                  repositories, clean task
│   ├── settings.gradle               AGP 8.9.1, Kotlin 2.1.20, plugin loader
│   ├── gradle.properties             JVM args, AndroidX flags
│   ├── gradle/wrapper/               Gradle 8.11.1 wrapper (jar + properties)
│   ├── gradlew, gradlew.bat
│   └── app/
│       ├── build.gradle              namespace, SDK levels, signing, Flutter
│       └── src/
│           ├── main/AndroidManifest.xml      all permissions, queries, activity
│           ├── main/kotlin/com/safeher/app/MainActivity.kt
│           │                                 native SMS + ACTION_CALL bridge
│           ├── main/res/                     icons, launch theme, colours
│           ├── debug/AndroidManifest.xml
│           └── profile/AndroidManifest.xml
└── lib/
    ├── main.dart                     entry point, loads SharedPreferences
    ├── app.dart                      MultiProvider + MaterialApp + bottom nav
    ├── models/
    │   ├── user_profile.dart         name, age, height, blood group, address, medical
    │   ├── emergency_contact.dart    contacts + the 4 fixed helplines
    │   └── app_settings.dart         countdown, chunk length, feature switches
    ├── providers/
    │   ├── profile_provider.dart
    │   ├── contacts_provider.dart    max 5 personal contacts, persisted
    │   ├── settings_provider.dart
    │   └── sos_provider.dart         the whole emergency state machine
    ├── services/
    │   ├── audio_recording_service.dart   continuous .m4a recording, 2-min chunks
    │   ├── video_recorder_service.dart    rear camera video
    │   ├── siren_service.dart             looping asset audio
    │   ├── location_service.dart          GPS fix + Maps link
    │   ├── sms_service.dart               sends to every contact
    │   ├── call_service.dart              dials the first contact
    │   ├── native_bridge.dart             MethodChannel wrapper
    │   ├── map_launcher.dart              opens the last fix in Google Maps
    │   ├── emergency_message_builder.dart the SMS body
    │   ├── permission_service.dart        permission list + requests
    │   ├── preferences_service.dart       SharedPreferences JSON helpers
    │   └── storage_paths.dart             where recordings are written
    ├── screens/
    │   ├── home_screen.dart          SOS button, status, live capture, activity log
    │   ├── profile_screen.dart       profile form
    │   ├── contacts_screen.dart      helplines + up to 5 personal contacts
    │   ├── settings_screen.dart      countdown, chunks, toggles, recordings, permissions
    │   └── permission_gate.dart      first-run permission screen
    ├── widgets/                      SOS button, status pill, cards, logo
    ├── theme/app_theme.dart          red + pink design system
    └── utils/date_labels.dart
```

---

## 2. Build requirements

| Tool | Version used to build and check this project |
|------|----------------------------------------------|
| Flutter | 3.50.2 (stable) — any Flutter 3.29 or newer works |
| Dart | 3.14.2 (ships with Flutter) |
| JDK | 17 (Android Gradle Plugin 8.9 requires 17) |
| Android SDK | compileSdk 36, build-tools 36.0.0 |
| Gradle | 8.11.1 (the wrapper downloads it) |
| Min Android | 7.0 (API 24) with current Flutter — `minSdk` follows `flutter.minSdkVersion`; targetSdk 36 |

Install the SDK pieces once:

```bash
sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.0.0"
flutter doctor          # everything under "Android toolchain" must be green
```

---

## 3. Build the APK

```bash
cd SafeHer
flutter pub get
flutter build apk --release
```

The APK lands at:

```
build/app/outputs/flutter-apk/app-release.apk
```

Other useful builds:

```bash
flutter build apk --release --split-per-abi   # smaller arm64-v8a / armeabi-v7a APKs
flutter build appbundle --release             # Play Store .aab
```

### Signing

Out of the box the release build is signed with the debug key, so
`flutter build apk --release` works on a fresh machine with no keystore. That is
fine for installing and testing on your own phone, but Play Store uploads and
app updates need your own key.

To sign with your own keystore, create one:

```bash
keytool -genkey -v -keystore safeher-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias safeher
```

Put the keystore somewhere safe (for example `android/app/safeher-release.jks`)
and add `android/key.properties`:

```properties
storeFile=safeher-release.jks
storePassword=your-store-password
keyAlias=safeher
keyPassword=your-key-password
```

`android/app/build.gradle` picks the file up automatically and switches the
release build to it. Do not commit either file.

---

## 4. Install and test on a real phone

A real phone with a SIM card is needed — the SMS and the call do not work on an
emulator.

1. On the phone: **Settings → About phone → tap Build number 7 times** to unlock
   Developer options, then **Developer options → USB debugging → On**.
2. Connect by USB, allow the debugging prompt on the phone, then:

```bash
flutter devices            # your phone must appear
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Without a cable: copy `app-release.apk` to the phone (Drive, WhatsApp to
yourself, USB storage), tap it in the file manager and allow
**Install unknown apps** for that file manager.

### First run

1. Grant every permission on the permission screen. Denying SMS or Phone makes
   the emergency sequence fail — the app tells you which step failed.
2. **Profile** tab: fill name, age, height, blood group, address, medical info,
   then **Save**. This is exactly what the SMS will contain.
3. **Contacts** tab: add up to 5 personal contacts. The four helplines
   (112, 100, 1091, 181) are always there and cannot be deleted.
4. **Home** tab: the red button is ready.

### Test the sequence

Use a second phone to watch the SMS arrive, or add your own number as the first
contact.

| Step | Expected result |
|------|-----------------|
| Tap the red button | 5-second countdown, tap again to cancel |
| Wait 5 seconds | Status turns to "Emergency Active - Recording..." |
| Watch the contact phone | SMS with name, age, height, blood group, address, medical info, "I am in danger. Please help me immediately!" and a Google Maps link |
| Listen | Siren plays, and after ~3 seconds the phone dials the first contact |
| Wait 2 minutes | Activity log shows "Audio chunk 1 saved"; recording keeps going |
| Tap the button again | Audio, video and siren stop; the last chunk and the video are saved |
| Tap the "Location" tile on Home | The captured fix opens in Google Maps |

Recordings are written to the app's private external folder:

```
/sdcard/Android/data/com.safeher.app/files/recordings/audio/
/sdcard/Android/data/com.safeher.app/files/recordings/video/
```

Pull them off the phone with:

```bash
adb shell ls /sdcard/Android/data/com.safeher.app/files/recordings/audio/
adb pull /sdcard/Android/data/com.safeher.app/files/recordings/audio/ ./audio
```

The path is also shown in **Settings → Recordings on this phone**.

---

## 5. How the SOS sequence works

`lib/providers/sos_provider.dart` is the only place that runs the sequence:

1. **Tap 1 (idle)** → 5-second countdown (`AppSettings.countdownSeconds`,
   3–10 s from Settings). Tap again to cancel.
2. **Countdown ends**:
   1. Location: high accuracy fix, 15 s timeout, falls back to the last known
      position.
   2. Audio: recording starts immediately and keeps running.
   3. Video: rear camera recording starts.
   4. SMS: one message per personal contact, sent silently through the native
      `SmsManager` (no SMS app opens).
   5. Siren: looping `assets/audio/siren.wav` at full volume.
   6. After 3 seconds: `ACTION_CALL` to the first personal contact.
3. **Tap 2 (active)** → audio stops and the last chunk is saved, video stops and
   is saved, siren stops, status returns to idle.

Each step is wrapped in its own try/catch: if the camera is busy or a
permission is missing, the failure is logged on the Home screen and the rest of
the sequence still runs.

### Audio chunking

`AudioRecordingService` runs one `AudioRecorder` and a `Timer` for the chunk
window (2 minutes by default, 1–5 minutes in Settings). When the timer fires,
the current file is closed, the next one is opened immediately and recording
continues — there is no pause between chunks, only the few milliseconds the file
switch takes. Files are AAC in an `.m4a` container:

```
audio_20261205_101500_chunk01.m4a
```

---

## 6. Permissions

| Permission | Why |
|------------|-----|
| `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` | live Google Maps link in the SMS |
| `SEND_SMS` | the emergency message |
| `CALL_PHONE` | automatic call to the first contact |
| `READ_PHONE_STATE` | phone state while placing the call |
| `CAMERA` | rear camera video |
| `RECORD_AUDIO` | continuous audio chunks |
| `WRITE_EXTERNAL_STORAGE` (≤ Android 12) | saving recordings on older phones |
| `POST_NOTIFICATIONS`, `WAKE_LOCK`, `VIBRATE` | status while the sequence runs |
| `INTERNET` | opening the Maps link |

All of them are declared in `android/app/src/main/AndroidManifest.xml`.

---

## 7. Troubleshooting

**SMS never arrives.** The `SEND_SMS` permission was denied, the SIM has no
balance/SMS pack, or a dual-SIM phone sent from the inactive SIM. Check the
Activity log on Home — it says how many messages went out.

**No call placed.** `CALL_PHONE` denied, or the phone is on a call already. The
app shows the error and keeps recording.

**Recording stops when the screen locks.** Android suspends the camera and the
microphone for background apps unless a foreground service is running. SafeHer
keeps working while the app is in the foreground, including with the screen on.
Keeping the screen awake during an SOS is the reliable way to use it.

**Chinese/Realme/Xiaomi phones stop the app.** Turn off battery optimisation for
SafeHer: **Settings → Apps → SafeHer → Battery → Unrestricted**, and enable
Autostart.

**`flutter build apk` fails on Gradle download.** Run it once with internet; the
wrapper fetches Gradle 8.11.1 into `~/.gradle`. Behind a proxy, export
`HTTPS_PROXY` first.

**"Could not resolve all files for configuration" for an AndroidX library.**
Delete `android/.gradle` and `~/.gradle/caches`, then rebuild.

---

## 8. Notes

- Everything stays on the phone. Nothing is uploaded anywhere; recordings are
  written to the app folder only.
- The app has no internet backend, so it works without data — only the Maps link
  in the SMS needs data on the receiver's phone.
- The countdown length, audio chunk length, SMS, audio, video, siren and
  auto-call can each be switched off in Settings.
