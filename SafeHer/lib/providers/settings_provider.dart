import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';
import '../services/preferences_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs);

  final PreferencesService _prefs;
  AppSettings _settings = const AppSettings();

  AppSettings get settings => _settings;

  int get countdownSeconds => _settings.countdownSeconds;
  bool get audioEnabled => _settings.audioEnabled;
  bool get videoEnabled => _settings.videoEnabled;
  bool get smsEnabled => _settings.smsEnabled;
  bool get sirenEnabled => _settings.sirenEnabled;
  bool get autoCallEnabled => _settings.autoCallEnabled;
  int get chunkMinutes => _settings.chunkMinutes;

  void load() {
    final Map<String, dynamic>? json =
        _prefs.getJson(PreferencesService.kSettings);
    if (json == null) return;
    _settings = AppSettings(
      countdownSeconds: (json['countdownSeconds'] as num?)?.toInt() ?? 5,
      audioEnabled: (json['audioEnabled'] as bool?) ?? true,
      videoEnabled: (json['videoEnabled'] as bool?) ?? true,
      smsEnabled: (json['smsEnabled'] as bool?) ?? true,
      sirenEnabled: (json['sirenEnabled'] as bool?) ?? true,
      autoCallEnabled: (json['autoCallEnabled'] as bool?) ?? true,
      chunkMinutes: (json['chunkMinutes'] as num?)?.toInt() ?? 2,
    );
    notifyListeners();
  }

  Future<void> _save() async {
    await _prefs.setJson(PreferencesService.kSettings, <String, dynamic>{
      'countdownSeconds': _settings.countdownSeconds,
      'audioEnabled': _settings.audioEnabled,
      'videoEnabled': _settings.videoEnabled,
      'smsEnabled': _settings.smsEnabled,
      'sirenEnabled': _settings.sirenEnabled,
      'autoCallEnabled': _settings.autoCallEnabled,
      'chunkMinutes': _settings.chunkMinutes,
    });
    notifyListeners();
  }

  Future<void> setCountdownSeconds(int value) async {
    _settings = _settings.copyWith(
        countdownSeconds: value.clamp(3, 10).toInt());
    await _save();
  }

  Future<void> setAudioEnabled(bool value) async {
    _settings = _settings.copyWith(audioEnabled: value);
    await _save();
  }

  Future<void> setVideoEnabled(bool value) async {
    _settings = _settings.copyWith(videoEnabled: value);
    await _save();
  }

  Future<void> setSmsEnabled(bool value) async {
    _settings = _settings.copyWith(smsEnabled: value);
    await _save();
  }

  Future<void> setSirenEnabled(bool value) async {
    _settings = _settings.copyWith(sirenEnabled: value);
    await _save();
  }

  Future<void> setAutoCallEnabled(bool value) async {
    _settings = _settings.copyWith(autoCallEnabled: value);
    await _save();
  }
}
