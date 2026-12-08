import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../models/app_settings.dart';
import '../models/emergency_contact.dart';
import '../models/user_profile.dart';
import '../services/audio_recording_service.dart';
import '../services/call_service.dart';
import '../services/emergency_message_builder.dart';
import '../services/location_service.dart';
import '../services/siren_service.dart';
import '../services/sms_service.dart';
import '../services/video_recorder_service.dart';
import '../utils/date_labels.dart';
import 'contacts_provider.dart';
import 'profile_provider.dart';
import 'settings_provider.dart';

enum SosStatus { idle, countdown, activating, active, stopping }

/// Owns the whole emergency sequence: countdown, SMS, audio, video, call,
/// siren, and the second tap that stops everything.
class SosProvider extends ChangeNotifier {
  SosProvider();

  ProfileProvider? _profile;
  ContactsProvider? _contacts;
  SettingsProvider? _settings;

  final AudioRecordingService audioService = AudioRecordingService();
  final VideoRecorderService videoService = VideoRecorderService();
  final SirenService sirenService = SirenService();
  final LocationService locationService = const LocationService();

  SosStatus _status = SosStatus.idle;
  int _secondsLeft = 0;
  String _statusLabel = 'Idle';
  String _detail = 'Tap the SOS button to alert your contacts';
  String? _lastError;
  String? _locationText;
  double? _latitude;
  double? _longitude;
  String? _videoPath;
  int _audioChunks = 0;
  DateTime? _startedAt;
  Duration _elapsed = Duration.zero;

  Timer? _countdownTimer;
  Timer? _elapsedTimer;
  final List<String> _events = <String>[];

  SosStatus get status => _status;
  int get secondsLeft => _secondsLeft;
  String get statusLabel => _statusLabel;
  String get detail => _detail;
  String? get lastError => _lastError;
  String? get locationText => _locationText;

  /// Raw coordinates of the fix used for the SOS SMS, so the home screen can
  /// open the same place in Google Maps with url_launcher.
  double? get latitude => _latitude;
  double? get longitude => _longitude;
  String? get videoPath => _videoPath;
  int get audioChunks => _audioChunks;
  Duration get elapsed => _elapsed;
  bool get isBusy =>
      _status == SosStatus.activating || _status == SosStatus.stopping;
  bool get isEmergencyActive => _status == SosStatus.active;
  bool get isRecordingAudio => audioService.isRecording;
  bool get isRecordingVideo => videoService.isRecording;
  List<String> get events => List<String>.unmodifiable(_events);

  String get elapsedText {
    final int minutes = _elapsed.inMinutes;
    final int seconds = _elapsed.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void bind({
    required ProfileProvider profile,
    required ContactsProvider contacts,
    required SettingsProvider settings,
  }) {
    _profile = profile;
    _contacts = contacts;
    _settings = settings;
  }

  /// The one entry point for the red button.
  Future<void> handleSosTap() async {
    if (_status == SosStatus.idle) {
      _beginCountdown();
      return;
    }
    if (_status == SosStatus.countdown) {
      _cancelCountdown();
      return;
    }
    if (_status == SosStatus.active) {
      await stopEmergency();
      return;
    }
    // activating / stopping: ignore extra taps until the sequence settles.
  }

  void _beginCountdown() {
    final int seconds = _settings?.countdownSeconds ?? 5;
    _lastError = null;
    _status = SosStatus.countdown;
    _secondsLeft = seconds;
    _statusLabel = 'Starting in $seconds';
    _detail = 'Tap the button again to cancel';
    _log('Countdown started ($seconds s)');
    notifyListeners();

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      _secondsLeft--;
      if (_secondsLeft <= 0) {
        timer.cancel();
        _countdownTimer = null;
        _activate();
      } else {
        _statusLabel = 'Starting in $_secondsLeft';
        notifyListeners();
      }
    });
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _status = SosStatus.idle;
    _secondsLeft = 0;
    _statusLabel = 'Idle';
    _detail = 'SOS cancelled. Tap the button to try again.';
    _log('Cancelled by user');
    notifyListeners();
  }

  Future<void> _activate() async {
    final ProfileProvider? profileProvider = _profile;
    final ContactsProvider? contactsProvider = _contacts;
    final AppSettings settings = _settings?.settings ?? const AppSettings();
    if (profileProvider == null || contactsProvider == null) return;

    _status = SosStatus.activating;
    _statusLabel = 'Sending help...';
    _detail = 'Collecting your location';
    _audioChunks = 0;
    _videoPath = null;
    _elapsed = Duration.zero;
    notifyListeners();

    final UserProfile profile = profileProvider.profile;
    final List<EmergencyContact> personal = contactsProvider.personalContacts;

    // 1. Location first — every other step wants it.
    Position? position;
    try {
      position = await locationService.getCurrentPosition();
    } catch (e) {
      _lastError = 'Location: $e';
    }
    _latitude = position?.latitude;
    _longitude = position?.longitude;
    _locationText = position == null
        ? null
        : '${position.latitude.toStringAsFixed(4)}, '
            '${position.longitude.toStringAsFixed(4)}';
    _log(position == null
        ? 'Location unavailable'
        : 'Location captured (${_locationText!})');
    notifyListeners();

    // 2. Audio — starts immediately and keeps running.
    if (settings.audioEnabled) {
      try {
        await audioService.start(
          chunkLength: Duration(minutes: settings.chunkMinutes),
          onChunkSaved: (String path, int index) {
            _audioChunks = index;
            _log('Audio chunk $index saved');
            notifyListeners();
          },
          onError: (String message) {
            _lastError = message;
            _log(message);
            notifyListeners();
          },
        );
        _log('Audio recording started');
      } catch (e) {
        _fail('Audio recording could not start', e);
      }
    } else {
      _log('Audio recording is switched off in Settings');
    }

    // 3. Video from the rear camera.
    if (settings.videoEnabled) {
      try {
        await videoService.start(
          onPreviewReady: notifyListeners,
          onError: (String message) {
            _lastError = message;
            _log(message);
            notifyListeners();
          },
        );
        _log('Video recording started (rear camera)');
      } catch (e) {
        _fail('Video recording could not start', e);
      }
    } else {
      _log('Video recording is switched off in Settings');
    }

    // 4. SMS to every personal contact.
    if (settings.smsEnabled) {
      if (personal.isEmpty) {
        _log('No personal contacts saved - no SMS sent');
      } else {
        final String message = EmergencyMessageBuilder.build(
          profile: profile,
          position: position,
        );
        try {
          final SmsResult result = await SmsService.sendToAll(
            personal.map((EmergencyContact c) => c.phone).toList(),
            message,
          );
          _log('SMS sent to ${result.sent.length} of ${personal.length} contacts');
          if (result.failed.isNotEmpty) {
            final String first = result.failed.values.first;
            _lastError = 'SMS to ${result.failed.length} contact(s) failed: $first';
          }
        } catch (e) {
          _fail('SMS could not be sent', e);
        }
      }
    } else {
      _log('SMS is switched off in Settings');
    }

    // 5. Siren.
    if (settings.sirenEnabled) {
      try {
        await sirenService.start();
        _log('Siren playing');
      } catch (e) {
        _fail('Siren could not start', e);
      }
    }

    _status = SosStatus.active;
    _statusLabel = 'Emergency Active - Recording...';
    _detail = 'Tap STOP to end the emergency';
    _startedAt = DateTime.now();
    _startElapsedTicker();
    _log('Emergency active');
    notifyListeners();

    // 6. Call the first personal contact, after a short pause so the
    //    recordings and SMS are already running before the call UI opens.
    if (settings.autoCallEnabled && personal.isNotEmpty) {
      await Future<void>.delayed(const Duration(seconds: 3));
      if (_status != SosStatus.active) return;
      try {
        await CallService.directCall(personal.first.phone);
        _log('Calling ${personal.first.name} (${personal.first.phone})');
      } catch (e) {
        _fail('Call to ${personal.first.name} failed', e);
      }
      notifyListeners();
    }
  }

  Future<void> stopEmergency() async {
    if (_status != SosStatus.active) return;

    _status = SosStatus.stopping;
    _statusLabel = 'Stopping...';
    _detail = 'Saving recordings';
    notifyListeners();

    _elapsedTimer?.cancel();
    _elapsedTimer = null;

    try {
      final String? lastAudio = await audioService.stop();
      if (lastAudio != null) {
        _log('Audio stopped, last chunk saved');
      }
    } catch (e) {
      _fail('Audio could not be closed cleanly', e);
    }

    try {
      final String? path = await videoService.stop();
      _videoPath = path;
      if (path != null) _log('Video saved');
    } catch (e) {
      _fail('Video could not be saved', e);
    }

    try {
      await sirenService.stop();
      _log('Siren stopped');
    } catch (e) {
      _fail('Siren could not be stopped', e);
    }

    _status = SosStatus.idle;
    _statusLabel = 'Idle';
    _detail = 'Emergency ended. Tap SOS again if you need help.';
    _startedAt = null;
    _log('Emergency stopped');
    notifyListeners();
  }

  void _startElapsedTicker() {
    _elapsedTimer?.cancel();
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final DateTime? startedAt = _startedAt;
      if (startedAt == null) return;
      _elapsed = DateTime.now().difference(startedAt);
      notifyListeners();
    });
  }

  void _fail(String what, Object error) {
    final String message = '$what: $error';
    _lastError = message;
    _log(message);
    notifyListeners();
  }

  void _log(String message) {
    final String time = DateLabels.clockWithSeconds(DateTime.now());
    _events.insert(0, '$time  $message');
    if (_events.length > 30) {
      _events.removeLast();
    }
  }

  void clearEvents() {
    _events.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _elapsedTimer?.cancel();
    audioService.dispose();
    videoService.dispose();
    sirenService.dispose();
    super.dispose();
  }
}
