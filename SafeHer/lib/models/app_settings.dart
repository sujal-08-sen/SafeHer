/// User controlled behaviour of the SOS sequence.
class AppSettings {
  const AppSettings({
    this.countdownSeconds = 5,
    this.audioEnabled = true,
    this.videoEnabled = true,
    this.smsEnabled = true,
    this.sirenEnabled = true,
    this.autoCallEnabled = true,
    this.chunkMinutes = 2,
  });

  final int countdownSeconds;
  final bool audioEnabled;
  final bool videoEnabled;
  final bool smsEnabled;
  final bool sirenEnabled;
  final bool autoCallEnabled;
  final int chunkMinutes;

  AppSettings copyWith({
    int? countdownSeconds,
    bool? audioEnabled,
    bool? videoEnabled,
    bool? smsEnabled,
    bool? sirenEnabled,
    bool? autoCallEnabled,
    int? chunkMinutes,
  }) {
    return AppSettings(
      countdownSeconds: countdownSeconds ?? this.countdownSeconds,
      audioEnabled: audioEnabled ?? this.audioEnabled,
      videoEnabled: videoEnabled ?? this.videoEnabled,
      smsEnabled: smsEnabled ?? this.smsEnabled,
      sirenEnabled: sirenEnabled ?? this.sirenEnabled,
      autoCallEnabled: autoCallEnabled ?? this.autoCallEnabled,
      chunkMinutes: chunkMinutes ?? this.chunkMinutes,
    );
  }
}
