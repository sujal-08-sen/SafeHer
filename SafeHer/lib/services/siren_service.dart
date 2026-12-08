import 'package:audioplayers/audioplayers.dart';

/// Loud looping siren, played from a bundled asset so it works offline.
class SirenService {
  SirenService();

  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;

  bool get isPlaying => _playing;

  Future<void> start() async {
    if (_playing) return;
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(1.0);
      await _player.play(AssetSource('audio/siren.wav'), volume: 1.0);
      _playing = true;
    } catch (e) {
      _playing = false;
      rethrow;
    }
  }

  Future<void> stop() async {
    if (!_playing) return;
    _playing = false;
    try {
      await _player.stop();
    } catch (_) {
      // Nothing to recover from if the player was already released.
    }
  }

  Future<void> dispose() async {
    await stop();
    await _player.dispose();
  }
}
